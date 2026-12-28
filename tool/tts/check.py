"""فاحص الصوت: يستمع إلى الجملة المولَّدة بنموذج تعرّف (Parakeet TDT 0.6B) ويقارنها بالنص صوتاً صوتاً.

يكشف ثلاثة أمور: صوتاً زائداً في أول الكلام (a run بدل run)، وصوتاً زائداً في آخره (ins بدل in)،
ونطقاً لا يُفهم. المقارنة بالأصوات لا بالحروف، فتتساوى sun وson. النموذج يخطئ أحياناً مع الكلمة
المنفردة، فتُسمع مرة ثانية بعد جملة تمهيد؛ لكن ما سُمع فيه صوت زائد لا يُقبل حتى إن صحّ في الثانية.
"""
import difflib
import os
import re

import numpy as np
import sherpa_onnx
import soxr

from pronounce import UnknownWord

NUMBERS = {str(i): w for i, w in enumerate(
    "zero one two three four five six seven eight nine ten eleven twelve".split())}
MIN_MATCH = {"word": 0.75, "line": 0.86}
# رموز misaki ورموز espeak إلى أبجدية واحدة، للمقارنة فقط.
SAME = [("A", "eɪ"), ("I", "aɪ"), ("O", "oʊ"), ("W", "aʊ"), ("Y", "ɔɪ"), ("ʤ", "dʒ"), ("ʧ", "tʃ"), ("ɾ", "t"),
        ("ᵻ", "ɪ"), ("ᵊ", "ə"), ("ɐ", "ə"), ("ʌ", "ə"), ("ɚ", "əɹ"), ("ɝ", "ɜɹ"), ("ɡ", "g"), ("r", "ɹ"), ("ɔ", "ɑ"), ("ɜ", "ə")]

# إملاء النموذج لأسماء المحتوى: يُعدّ مطابقاً إن كان الاسم في الجملة المطلوبة.
SPELLED = {"lena": "lina", "leena": "lina", "kareem": "karim", "sarah": "sara", "zara": "sara", "hoda": "huda", "houda": "huda",
           "hooda": "huda", "noor": "nour", "nur": "nour", "newer": "nour", "hasan": "hassan", "romy": "rami", "ramy": "rami",
           "ronna": "rana", "rauna": "rana", "ahmed": "ahmad", "yusuf": "yousef", "yusef": "yousef", "mom": "mum",
           "konafa": "kunafa", "kanafa": "kunafa", "knafa": "kunafa", "kunafe": "kunafa", "makluba": "maqluba",
           "maklouba": "maqluba", "maqlouba": "maqluba", "musahan": "musakhan", "musaken": "musakhan",
           "hum": "hmm", "hm": "hmm", "hem": "hmm", "huh": "ha", "hah": "ha"}


def norm(t):
    return [NUMBERS.get(w, w) for w in re.findall(r"[a-z0-9']+", t.lower().replace("’", "'").replace("-", " "))]


def sounds(ph):
    for a, b in SAME:
        ph = ph.replace(a, b)
    return re.sub(r"[^a-zæðŋəɛɪʃʊʒθɹɑ]", "", ph)


def extra_sound(want, got):
    """صوت زائد في أحد الطرفين: ما سُمع هو المطلوب كاملاً ومعه حرف أو أكثر."""
    if len(got) <= len(want) or not want:
        return ""
    if got.startswith(want):
        return "end"
    return "start" if got.endswith(want) else ""


class Checker:
    def __init__(self, model_dir, engine, threads=1):
        p = lambda n: os.path.join(model_dir, n)
        self.rec = sherpa_onnx.OfflineRecognizer.from_transducer(
            encoder=p("encoder.int8.onnx"), decoder=p("decoder.int8.onnx"), joiner=p("joiner.int8.onnx"),
            tokens=p("tokens.txt"), num_threads=threads, model_type="nemo_transducer")
        self.engine = engine
        self._intro, self._word = {}, {}

    def hear(self, x16, pad=0.5):
        s, z = self.rec.create_stream(), np.zeros(int(pad * 16000), np.float32)
        s.accept_waveform(16000, np.concatenate([z, x16, z]))
        self.rec.decode_stream(s)
        return s.result.text.strip()

    def _heard_sounds(self, words):
        """ما سُمع قد يكون كلمة ليست في القاموس: يُؤخذ نطقها التقريبي من espeak."""
        out = []
        for w in words:
            if w not in self._word:
                try:
                    self._word[w] = sounds(self.engine.pronounce(w))
                except UnknownWord:
                    self._word[w] = sounds(self.engine.kokoro.tokenizer.phonemize(w, self.engine.lang))
            out.append(self._word[w])
        return "".join(out)

    def compare(self, text, heard):
        """(درجة التطابق، موضع الصوت الزائد إن وُجد)"""
        asked = norm(text)
        w = [SPELLED[h] if SPELLED.get(h) in asked else h for h in norm(heard)]
        if w == asked:
            return 1.0, ""
        want, got = sounds(self.engine.pronounce(text)), self._heard_sounds(w)
        if want == got:
            return 1.0, ""
        return difflib.SequenceMatcher(None, want, got, autojunk=False).ratio(), extra_sound(want, got)

    def intro(self, voice):
        k = (voice["kokoro"], voice.get("shift", 1.0))
        if k not in self._intro:
            x = soxr.resample(self.engine.say("Please say the word:", voice, 0.95), 24000, 16000)
            self._intro[k] = np.concatenate([x, np.zeros(3200, np.float32)])
        return self._intro[k]

    def judge(self, text, samples, voice):
        """(مقبول، النتيجة، ما سُمع)"""
        x = soxr.resample(samples, 24000, 16000).astype(np.float32)
        short = len(norm(text)) <= 3
        heard = self.hear(x)
        score, extra = self.compare(text, heard)
        if short and score < 1 and not extra:
            w = norm(self.hear(np.concatenate([self.intro(voice), x])))
            if "word" in w:
                again = " ".join(w[w.index("word") + 1:])
                score2, extra2 = self.compare(text, again)
                score2 = min(score2, 0.97)  # وُضح بالتمهيد لا وحده: مقبول، ويُبحث عن أوضح منه
                if score2 > score:
                    heard, score, extra = again, score2, extra2
        return (not extra and score >= MIN_MATCH["word" if short else "line"], score - (0.5 if extra else 0), heard)
