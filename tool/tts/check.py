"""فاحص الصوت: يستمع إلى الجملة المولَّدة بنموذج تعرّف (Whisper base.en) ويقارنها بالنص.

يكشف أمرين: كلمة زائدة قبل الكلام (a run بدل run)، ونطقاً لا يُفهم. المقارنة بالأصوات لا بالحروف،
فتتساوى sun وson. النموذج يخطئ أحياناً مع الكلمة المنفردة، فتُسمع مرة ثانية بعد جملة تمهيد.
"""
import difflib
import os
import re

import numpy as np
import sherpa_onnx
import soxr

NUMBERS = {str(i): w for i, w in enumerate(
    "zero one two three four five six seven eight nine ten eleven twelve".split())}
EXTRA = set("a an and the i uh ah oh er um it it's its as or eh hey at he her to of are ha huh i'm in is be so".split())
MIN_MATCH = {"word": 0.7, "line": 0.8}


def norm(t):
    return [NUMBERS.get(w, w) for w in re.findall(r"[a-z0-9']+", t.lower().replace("’", "'").replace("-", " "))]


def collapse(w):
    """النموذج يكرر الكلمة القصيرة أحياناً: cat cat cat ← cat."""
    for n in range(1, len(w) // 2 + 1):
        if all(w[i] == w[i % n] for i in range(len(w))):
            return w[:n]
    return w


def lead_extra(text, heard):
    a, b = norm(text), heard
    return bool(a) and len(b) > 1 and b[0] != a[0] and b[0] in EXTRA and b[1][:3] == a[0][:3]


class Checker:
    def __init__(self, model_dir, engine, threads=1):
        p = os.path.join(model_dir, "base.en")
        self.rec = sherpa_onnx.OfflineRecognizer.from_whisper(
            encoder=p + "-encoder.int8.onnx", decoder=p + "-decoder.int8.onnx", tokens=p + "-tokens.txt",
            num_threads=threads)
        self.engine = engine
        self._intro, self._ph = {}, {}

    def hear(self, x16, pad=0.3):
        s, z = self.rec.create_stream(), np.zeros(int(pad * 16000), np.float32)
        s.accept_waveform(16000, np.concatenate([z, x16, z]))
        self.rec.decode_stream(s)
        return norm(s.result.text)

    def _sounds(self, words):
        k = " ".join(words)
        if k not in self._ph:
            self._ph[k] = re.sub("[ˈˌː ]", "", self.engine.phonemes(k)) if k else ""
        return self._ph[k]

    def match(self, text, heard):
        return difflib.SequenceMatcher(None, self._sounds(norm(text)), self._sounds(heard), autojunk=False).ratio()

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
        heard = [collapse(self.hear(x))]
        if short and (self.match(text, heard[0]) < 0.85 or lead_extra(text, heard[0])):
            w = self.hear(np.concatenate([self.intro(voice), x]))
            if "word" in w:
                w = collapse(w[w.index("word") + 1:])
                if w:
                    heard.append(w)
        best = max(heard, key=lambda h: self.match(text, h))
        score = self.match(text, best)
        extra = all(lead_extra(text, h) for h in heard)
        return (not extra and score >= MIN_MATCH["word" if short else "line"], score - (0.5 if extra else 0), " ".join(best))
