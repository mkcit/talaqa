"""نطق النص: يحوّل الإنجليزية إلى رموز النطق التي تدرّب عليها نموذج Kokoro.

المصدر قاموس misaki الأمريكي، ومعه تحليل نحوي يميّز read الماضي من الحاضر وuse الفعل من الاسم.
ما ليس في القاموس (أسماء عربية وأماكن وأطعمة) نطقه في lexicon.json، وفيه أيضاً تصحيح ما يخطئ فيه
التحليل النحوي، بالجملة نفسها. كلمة لا نطق لها توقف التوليد: لا يُخمَّن نطق.

لماذا: كانت الرموز تؤخذ من espeak مباشرة، ورموزه غير التي تدرّب عليها النموذج، فتصل work بلا r،
وHuda تُنطق Hyuda، وread الماضي يُنطق حاضراً.
"""
import json
import os
import re

from num2words import num2words

HERE = os.path.dirname(os.path.abspath(__file__))
_WORD = r"[A-Za-zé]+(?:['’-][A-Za-zé]+)*"
_DIGITS = "oh one two three four five six seven eight nine".split()
_MONTHS = "January|February|March|April|May|June|July|August|September|October|November|December"
# أسماء الحروف عند تهجئة اسم: O-M-A-R.
_LETTERS = dict(zip("ABCDEFGHIJKLMNOPQRSTUVWXYZ", (
    "ˈA bˈi sˈi dˈi ˈi ˈɛf ʤˈi ˈAʧ ˈI ʤˈA kˈA ˈɛl ˈɛm ˈɛn ˈO pˈi kjˈu ˈɑɹ ˈɛs tˈi jˈu vˈi dˈʌbᵊlju ˈɛks wˈI zˈi").split()))


class UnknownWord(Exception):
    pass


def _say_digits(m):
    return " ".join(_DIGITS[int(d)] for d in m[0])


def _ordinal(n):
    return num2words(n, to="ordinal")


def _amount(m):
    """5,000 و$10,000: القاموس يقرأ الأصفار بعد الفاصلة رقماً رقماً، فنكتب العدد كلمات."""
    n = num2words(int(m[2].replace(",", ""))).replace(",", "").replace("-", " ")
    return n + (" dollars" if m[1] else "")


def spoken(text):
    """النص كما يُقرأ: الشرطة المائلة وقفة، والأقواس لا تُنطق، ورقم الهاتف رقماً رقماً."""
    t = re.sub(r"\s*/\s*", ", ", text).replace("(", "").replace(")", "")
    t = re.sub(r"([.!?]),", r"\1", t)
    t = re.sub(r"(\$?)\b(\d{1,3}(?:,\d{3})+|(?<=\$)\d+)\b", _amount, t)
    # 059 234 5678: يبدأ بصفر، فهو هاتف لا عدد. الفاصلة بين المجموعات وقفة قصيرة كما يقولها الناس.
    t = re.sub(r"\b0\d+(?:,? \d{3})*(?:,? \d{4})?\b",
               lambda m: ", ".join(_say_digits(g) for g in re.finditer(r"\d+", m[0])), t)
    t = re.sub(r"\b\d(?:-\d)+\b", lambda m: ", ".join(_say_digits(g) for g in re.finditer(r"\d", m[0])), t)
    # 12 March يُقرأ the twelfth of March.
    t = re.sub(rf"\b(the )?(\d{{1,2}}) ({_MONTHS})\b", lambda m: f"the {_ordinal(int(m[2]))} of {m[3]}", t)
    # الوقت 10:15.
    t = re.sub(r"\b(\d{1,2}):(\d\d)\b", lambda m: f"{int(m[1])} {m[2]}", t)
    return re.sub(r"\s+", " ", t).strip()


class Pronouncer:
    def __init__(self):
        from misaki import en

        lex = json.load(open(os.path.join(HERE, "lexicon.json"), encoding="utf-8"))
        # IT الاختصار غير it الضمير: ما كُتب بحروف كبيرة كلها يُطابق كما هو.
        self.exact = {k: v for k, v in lex["words"].items() if k.isupper() and len(k) > 1}
        self.words = {k.lower(): v for k, v in lex["words"].items() if k not in self.exact}
        self.lines = lex["lines"]
        self.as_text = lex["asText"]
        self.g2p = en.G2P(trf=False, british=False, fallback=self._unknown)
        for uk, us in lex["spelling"].items():
            self.words[uk] = self.g2p(us)[0]
        self._cache = {}

    def _unknown(self, token):
        raise UnknownWord(f"لا نطق لكلمة «{token.text}»: أضفها إلى tool/tts/lexicon.json")

    def _marked(self, text):
        """يضع نطق القاموس الخاص داخل النص بصيغة misaki: [word](/phonemes/)."""
        fixes = {k.lower(): v for k, v in self.lines.get(text, {}).items()}

        def one(m):
            w = m[0].replace("’", "'")
            if re.fullmatch(r"[A-Z](?:-[A-Z])+", w):
                return ", ".join(f"[{c}](/{_LETTERS[c]}/)" for c in w.split("-"))
            ps = fixes.get(w.lower()) or self.exact.get(w) or self.words.get(w.lower())
            return f"[{m[0]}](/{ps}/)" if ps else m[0]

        for written, said in self.as_text.items():
            text = re.sub(rf"\b{re.escape(written)}\b", said, text)
        t = re.sub(_WORD, one, spoken(text))
        # used to: اعتاد، مثل I used to وI'm used to. أما it is used to make فغاية، وليست في المحتوى.
        t = re.sub(r"\bused to\b", "[used](/jˈust/) to", t)
        return re.sub(r"\b(did(?:n't)?\b[^.?!]*) use to\b", r"\1 [use](/jˈus/) to", t, flags=re.I)

    def tokens(self, text):
        return self.g2p(self._marked(text))[1]

    def __call__(self, text):
        if text not in self._cache:
            self._cache[text] = self.g2p(self._marked(text))[0].strip()
        return self._cache[text]
