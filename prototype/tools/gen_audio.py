"""Generate Korean pronunciation audio for the prototype with Typecast (voice: 시연).

Usage (from the repo root):
    python3 prototype/tools/gen_audio.py            # creates missing files only
    python3 prototype/tools/gen_audio.py --force    # regenerates everything

The API key is read from the TYPECAST_API_KEY environment variable or the
gitignored .env.local file. It is never written into generated files.
Existing files are skipped so credits are not spent twice.
"""
import json
import os
import sys
import time
import urllib.error
import urllib.request

API_URL = "https://api.typecast.ai/v1/text-to-speech"
VOICE_ID = "tc_6568164fe05ddffee8b0e271"  # 시연 (Siyeon), female young adult, ssfm-v30
MODEL = "ssfm-v30"
# Typecast integration attribution (kept static on purpose)
USER_AGENT = (
    "typecast-direct/1 python-urllib typecast-integration/1 "
    "(source=api-page; generated_by=claude-code)"
)
OUT_DIR = os.path.join(os.path.dirname(__file__), "..", "audio")

# id -> (keyword as spoken, sentence). Spoken forms differ from the sign only where
# the TTS would misread Latin letters or digits (GS25).
ENTRIES = {
    "yakguk": ("약국", "두통약 있어요?"),
    "hotteok": ("호떡", "호떡 두 개 주세요."),
    "iyongwon": ("이용원", "짧게 잘라 주세요."),
    "bakery": ("베이커리", "이 빵 하나 포장해 주세요."),
    "gimbap": ("김밥", "김밥 한 줄 포장해 주세요."),
    "sujebi": ("수제비", "수제비 2인분 주세요."),
    "chigwa": ("치과", "이가 아파서 왔어요."),
    "dabang": ("다방", "커피 한 잔 주세요."),
    "gs25": ("지에스 이십오", "봉투 하나 주세요."),
    "hansot": ("한솥", "치킨마요 하나 포장해 주세요."),
    "uiwon": ("의원", "진료 받을 수 있어요?"),
    "odeng": ("오뎅", "오뎅 하나 주세요."),
    "parisbaguette": ("파리바게뜨", "케이크 예약할 수 있어요?"),
    "naganeungot": ("나가는 곳", "나가는 곳이 어디예요?"),
    "chulgu": ("출구", "3번 출구가 어디예요?"),
    "garatanun": ("갈아타는 곳", "2호선 갈아타는 곳이 어디예요?"),
    "chulbal": ("출발", "출발 층이 몇 층이에요?"),
    "dochak": ("도착", "몇 시에 도착해요?"),
    "ipgukjang": ("입국장", "입국장에서 만나요."),
    "hwanjeon": ("환전", "달러를 원으로 바꿔 주세요."),
    "hwajangsil": ("화장실", "화장실이 어디예요?"),
    "gwangwang": ("관광경찰", "길을 잃었어요. 도와주세요."),
    "jjimjilbang": ("찜질방", "한 명에 얼마예요?"),
    "24si": ("이십사 시", "24시간 해요?"),
}


def api_key():
    key = os.environ.get("TYPECAST_API_KEY")
    if not key and os.path.exists(".env.local"):
        for line in open(".env.local", encoding="utf-8"):
            if line.startswith("TYPECAST_API_KEY="):
                key = line.split("=", 1)[1].strip()
    if not key:
        sys.exit("TYPECAST_API_KEY is not set (env var or .env.local)")
    return key


def synthesize(key, text, is_sentence):
    body = {
        "voice_id": VOICE_ID,
        "model": MODEL,
        "language": "kor",
        "text": text,
        # Single words: neutral preset. Sentences: Smart Emotion with a polite in-shop context.
        "prompt": (
            {
                "emotion_type": "smart",
                "previous_text": "가게에 들어가서 점원에게 공손하게 말한다.",
                "next_text": "감사합니다.",
            }
            if is_sentence
            else {"emotion_type": "preset", "emotion_preset": "normal"}
        ),
        "output": {"audio_format": "mp3", "audio_tempo": 0.9, "target_lufs": -16},
    }
    req = urllib.request.Request(
        API_URL,
        data=json.dumps(body).encode("utf-8"),
        headers={
            "X-API-KEY": key,
            "Content-Type": "application/json",
            "User-Agent": USER_AGENT,
        },
        method="POST",
    )
    for attempt in range(3):
        try:
            with urllib.request.urlopen(req, timeout=60) as res:
                return res.read()
        except urllib.error.HTTPError as e:
            if e.code == 429 and attempt < 2:
                time.sleep(2 * (attempt + 1))
                continue
            detail = e.read().decode("utf-8", "replace")[:300]
            sys.exit(f"Typecast HTTP {e.code} for {text!r}: {detail}")


def main():
    force = "--force" in sys.argv
    key = api_key()
    os.makedirs(OUT_DIR, exist_ok=True)
    made = 0
    for entry_id, (word, sentence) in ENTRIES.items():
        for suffix, text, is_sentence in (("kw", word, False), ("ko", sentence, True)):
            path = os.path.join(OUT_DIR, f"{entry_id}_{suffix}.mp3")
            if os.path.exists(path) and not force:
                continue
            audio = synthesize(key, text, is_sentence)
            with open(path, "wb") as f:
                f.write(audio)
            made += 1
            print(f"{os.path.basename(path)}  {len(audio) // 1024} KB  {text}")
    print(f"done: {made} file(s) generated")


if __name__ == "__main__":
    main()
