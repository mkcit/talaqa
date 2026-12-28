"""محرك الصوت: نموذج Kokoro مع إصلاح الصوت الزائد في أول الكلام وآخره.

النموذج يأخذ رقم سرعة واحداً يقسم به مدة كل رمز، ومنها رمزا الصمت في الطرفين. عند الإبطاء يطول
صمت البداية فيملؤه النموذج بصوت علة، فتُسمع run كأنها a run. هنا نفتح مدخل السرعة ليقبل قيمة لكل
رمز: الحروف وحدها تبطؤ، والصمت وعلامات الترقيم بطولها الطبيعي. ونُخرج المدد لنقصّ الطرفين بدقة.

وفي الآخر يمدّ النموذج الحرف الأخير نحو نصف ثانية ثم يخرج معه نفَساً، فيُسمع in كأنها ins وburn كأنها
burned. لذلك يُسرَّع الحرف الأخير قبل الوقف وحده (endings)، والنطق من pronounce.py لا من espeak.
"""
import os

import numpy as np
import onnx
import onnxruntime as ort
import soxr
from kokoro_onnx import Kokoro
from onnx import TensorProto, helper

from pronounce import Pronouncer

SR = 24000
FRAME = 600  # عيّنات كل وحدة مدة في النموذج
PUNCT = set('.,!?;:—…"()“”')
VOWELS = set("AIOWYiuɑɔəɛɜɪʊʌæᵊᵻɐ")
HISSING = set("szfvθðʃʒʧʤ")
# تسريع الحرف الأخير قبل الوقف: (ساكن، ساكن احتكاكي، علة). الاحتكاكي طويل بطبعه، وتقصيره يخفي s الجمع.
ENDINGS = (2.0, 1.3, 1.0)
_DURATIONS = "/encoder/Clip_output_0"


def _open_speed(src, dst):
    m = onnx.load(src)
    speed = next(i for i in m.graph.input if i.name == "speed")
    dims = speed.type.tensor_type.shape.dim
    del dims[:]
    dims.add().dim_param = "speed_batch"
    dims.add().dim_param = "speed_length"
    m.graph.output.append(helper.make_tensor_value_info(_DURATIONS, TensorProto.FLOAT, None))
    onnx.save(m, dst + ".tmp")
    os.replace(dst + ".tmp", dst)


def trim(x, threshold=0.006, margin=int(0.04 * SR)):
    loud = np.nonzero(np.abs(x) > threshold)[0]
    return x[:0] if len(loud) == 0 else x[max(0, loud[0] - margin): loud[-1] + margin]


class Engine:
    def __init__(self, model_dir, lang="en-us", threads=0):
        base = os.path.join(model_dir, "kokoro-v1.0.onnx")
        fixed = os.path.join(model_dir, "kokoro-v1.0-tokenspeed.onnx")
        if not os.path.exists(fixed):
            _open_speed(base, fixed)
        self.kokoro = Kokoro(base, os.path.join(model_dir, "voices-v1.0.bin"))
        opts = ort.SessionOptions()
        opts.intra_op_num_threads = threads
        self.session = ort.InferenceSession(fixed, opts, providers=["CPUExecutionProvider"])
        self.lang = lang
        self.pronounce = Pronouncer()

    def phonemes(self, text):
        """رموز النطق، وتنتهي دائماً بعلامة وقف: الكلمة المنفردة بلا وقف تنقطع أو يعلو آخرها."""
        ph = self.pronounce(text)
        return ph if ph.rstrip('"“” ')[-1:] in tuple(".!?…,") else ph + "."

    def say(self, text, voice, speed, endings=ENDINGS, manner="plain"):
        """voice: {"kokoro": الاسم، "shift": اختياري}. يعيد عيّنات بلا صمت في الطرفين.

        manner للكلمة المنفردة، والنموذج أضعف فيها من الجملة: plain وحدها، وagain تُقال مرتين وتُؤخذ
        الثانية، وcalm بنبرة الجمل المتوسطة لا بنبرة الكلمة القصيرة. الفاحص يختار أوضحها.
        """
        shift = voice.get("shift", 1.0)
        tk = self.kokoro.tokenizer
        ph = "".join(c for c in self.phonemes(text) if tk.tokenize(c))
        before = len(ph) + 1 if manner == "again" else 0
        if before:
            ph = f"{ph} {ph}"
        # نافذة النموذج 510 رموز؛ أطول جمل المحتوى أقصر منها بكثير.
        assert 0 < len(ph) <= 510, (len(ph), text)
        tokens = tk.tokenize(ph)
        styles = self.kokoro.get_voice_style(voice["kokoro"])
        row = 30 if manner == "calm" else min(len(tokens), len(styles))
        style = styles[row - 1].astype(np.float32).reshape(1, 256)
        # صوت الطفل يُولَّد أبطأ بمقدار shift ثم تُسرَّع العيّنات بالمقدار نفسه: السرعة ثابتة والطبقة أعلى.
        s = speed / shift
        speeds = [1.0 if c in PUNCT else s for c in ph]
        for i, c in enumerate(ph):
            if ph[i + 1: i + 2] in tuple(".!?,") and c not in PUNCT and c not in " ˈˌ":
                speeds[i] *= endings[2 if c in VOWELS else 1 if c in HISSING else 0]
        speeds = np.array([[1.0, *speeds, 1.0]], np.float32)
        audio, dur = self.session.run(
            None, {"tokens": np.array([[0, *tokens, 0]], np.int64), "style": style, "speed": speeds})
        audio, dur = np.asarray(audio).ravel().copy(), np.asarray(dur).ravel().astype(int)
        n = len(ph)  # هامش البداية واسع: حروف مثل sh وs تبدأ داخل صمت البداية.
        while n > before and (ph[n - 1] in PUNCT or ph[n - 1] == " "):
            n -= 1
        if n > before:
            start = max(0, int(dur[: before + 1].sum() * FRAME - 0.13 * SR))
            end = min(len(audio), int(dur[: n + 1].sum() * FRAME + 0.10 * SR))
            audio = audio[start:end]
            a, b = int(0.012 * SR), int(0.06 * SR)
            audio[:a] *= np.linspace(0, 1, a)
            audio[-b:] *= np.linspace(1, 0, b)
        if shift != 1.0:
            audio = soxr.resample(audio, SR * shift, SR, quality="VHQ")
        return trim(audio.astype(np.float32))
