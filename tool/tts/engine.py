"""محرك الصوت: نموذج Kokoro مع إصلاح الصوت الزائد «أ» قبل الكلام.

النموذج يأخذ رقم سرعة واحداً يقسم به مدة كل رمز، ومنها رمزا الصمت في الطرفين. عند الإبطاء يطول
صمت البداية فيملؤه النموذج بصوت علة، فتُسمع run كأنها a run. هنا نفتح مدخل السرعة ليقبل قيمة لكل
رمز: الحروف وحدها تبطؤ، والصمت وعلامات الترقيم بطولها الطبيعي. ونُخرج المدد لنقصّ الطرفين بدقة.
"""
import os
import re

import numpy as np
import onnx
import onnxruntime as ort
import soxr
from kokoro_onnx import Kokoro
from onnx import TensorProto, helper

SR = 24000
FRAME = 600  # عيّنات كل وحدة مدة في النموذج
PUNCT = set('.,!?;:—…"()“”')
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


def spoken(text):
    """النص كما يُقرأ: الشرطة المائلة وقفة لا كلمة slash، والأقواس لا تُنطق."""
    t = re.sub(r"\s*/\s*", ", ", text).replace("(", "").replace(")", "")
    t = re.sub(r"([.!?]),", r"\1", t)
    return re.sub(r"\s+", " ", t).strip()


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

    def phonemes(self, text):
        return self.kokoro.tokenizer.phonemize(text, self.lang)

    def say(self, text, voice, speed):
        """voice: {"kokoro": الاسم، "shift": اختياري}. يعيد عيّنات بلا صمت في الطرفين."""
        shift = voice.get("shift", 1.0)
        tk = self.kokoro.tokenizer
        ph = "".join(c for c in self.phonemes(spoken(text)) if tk.tokenize(c))
        # نافذة النموذج 510 رموز؛ أطول جمل المحتوى أقصر منها بكثير.
        assert 0 < len(ph) <= 510, (len(ph), text)
        tokens = tk.tokenize(ph)
        styles = self.kokoro.get_voice_style(voice["kokoro"])
        style = styles[min(len(tokens), len(styles)) - 1].astype(np.float32).reshape(1, 256)
        # صوت الطفل يُولَّد أبطأ بمقدار shift ثم تُسرَّع العيّنات بالمقدار نفسه: السرعة ثابتة والطبقة أعلى.
        s = speed / shift
        speeds = np.array([[1.0] + [1.0 if c in PUNCT else s for c in ph] + [1.0]], np.float32)
        audio, dur = self.session.run(
            None, {"tokens": np.array([[0, *tokens, 0]], np.int64), "style": style, "speed": speeds})
        audio, dur = np.asarray(audio).ravel().copy(), np.asarray(dur).ravel().astype(int)
        n = len(ph)  # هامش البداية واسع: حروف مثل sh وs تبدأ داخل صمت البداية.
        while n and (ph[n - 1] in PUNCT or ph[n - 1] == " "):
            n -= 1
        if n:
            start = max(0, int(dur[0] * FRAME - 0.13 * SR))
            end = min(len(audio), int(dur[: n + 1].sum() * FRAME + 0.10 * SR))
            audio = audio[start:end]
            a, b = int(0.012 * SR), int(0.06 * SR)
            audio[:a] *= np.linspace(0, 1, a)
            audio[-b:] *= np.linspace(1, 0, b)
        if shift != 1.0:
            audio = soxr.resample(audio, SR * shift, SR, quality="VHQ")
        return trim(audio.astype(np.float32))
