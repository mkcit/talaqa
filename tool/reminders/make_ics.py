"""يولّد ملفات التذكير اليومي (.ics) لكل وقت في اليوم، حسب assets/config/reminder.config.json.

الاستعمال: python3 tool/reminders/make_ics.py <مجلد الإخراج>
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
APP_URL = "https://mkcit.github.io/talaqa/"


def fold(line: str) -> str:
    # سطر iCalendar لا يتجاوز 75 بايتاً؛ الباقي يُكمل في سطر يبدأ بمسافة، دون قطع حرف عربي.
    out, cur = [], b""
    for ch in line:
        b = ch.encode("utf-8")
        if len(cur) + len(b) > (75 if not out else 74):
            out.append(cur.decode("utf-8"))
            cur = b""
        cur += b
    out.append(cur.decode("utf-8"))
    return "\r\n ".join(out)


def ics(hh: int, mm: int, duration: int) -> str:
    lines = [
        "BEGIN:VCALENDAR",
        "VERSION:2.0",
        "PRODID:-//Talaqa//Daily reminder//AR",
        "CALSCALE:GREGORIAN",
        "METHOD:PUBLISH",
        "BEGIN:VEVENT",
        f"UID:talaqa-daily-{hh:02d}{mm:02d}@mkcit.github.io",
        "DTSTAMP:20261215T000000Z",
        # وقت «عائم» بلا منطقة زمنية: يرن في الساعة نفسها بتوقيت الجهاز.
        f"DTSTART:20260101T{hh:02d}{mm:02d}00",
        f"DURATION:PT{duration}M",
        "RRULE:FREQ=DAILY",
        "SUMMARY:طلاقة: جلسة الإنجليزية",
        f"DESCRIPTION:افتح «طلاقة» وابدأ جلسة اليوم. {APP_URL}",
        f"URL:{APP_URL}",
        "BEGIN:VALARM",
        "ACTION:DISPLAY",
        "DESCRIPTION:وقت جلسة الإنجليزية في «طلاقة»",
        "TRIGGER:PT0M",
        "END:VALARM",
        "END:VEVENT",
        "END:VCALENDAR",
    ]
    return "\r\n".join(fold(l) for l in lines) + "\r\n"


def main() -> None:
    out = sys.argv[1]
    cfg = json.load(open(os.path.join(ROOT, "assets", "config", "reminder.config.json"), encoding="utf-8"))
    os.makedirs(out, exist_ok=True)
    n = 0
    for minute in range(0, 24 * 60, cfg["stepMinutes"]):
        hh, mm = divmod(minute, 60)
        with open(os.path.join(out, f"{hh:02d}-{mm:02d}.ics"), "w", encoding="utf-8", newline="") as fh:
            fh.write(ics(hh, mm, cfg["durationMinutes"]))
        n += 1
    print(f"{n} reminder files in {out}")


if __name__ == "__main__":
    main()
