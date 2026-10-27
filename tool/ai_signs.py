"""그린 간판(임시)을 생성형 AI(Gemini) 이미지로 바꾼다(PRD 9.2 v1.0.1, 실사진을 구할 때까지).

사용:
  python3 tool/ai_signs.py --list-models            # 쓸 수 있는 이미지 모델 보기
  python3 tool/ai_signs.py --limit 10               # 앞에서 10장만(시험)
  python3 tool/ai_signs.py --only bunsik,yakguk     # 고른 항목만
  python3 tool/ai_signs.py --dry-run --limit 3      # 프롬프트만 보기(호출 안 함)

하는 일:
  1. images.yaml에서 source drawn인 항목을 고른다. 브랜드(matchType brand)는 상표 문제로 건너뛴다(그림 유지).
  2. Gemini 이미지 모델로 "한국 거리의 실제 같은 간판 사진"을 만든다. 글자는 카드 키워드만, 로고·상호·영어·사람 얼굴 없음.
  3. macOS Vision 글자 인식으로 키워드가 그대로 읽히는지 확인한다. 틀리면 다시(최대 --tries번), 끝내 틀리면 그림 유지.
  4. 긴 변 720px WebP(q45)로 줄여 content/images/<id>_ai.webp, images.yaml의 drawn 기록을 source ai로 바꾼다
     (keywordBox = 인식한 글자 위치). 원본 PNG는 content/.ai_raw/(git 제외)에 둔다.
  5. 끝나면 앱 내장 팩을 다시 만든다(--no-build로 생략).
키: 저장소 루트 .env.local의 GEMINI_API_KEY(채팅·로그에 찍지 않는다). 모델은 GEMINI_IMAGE_MODEL로 바꿀 수 있다.
나중에 실사진은 tool/replace_photo.py가 ai 기록도 그대로 바꾼다.
"""
import argparse, base64, json, os, re, subprocess, sys, time, urllib.error, urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'tool'))
API = 'https://generativelanguage.googleapis.com/v1beta'
RAW = os.path.join(ROOT, 'content/.ai_raw')


def env_key():
    for line in open(os.path.join(ROOT, '.env.local'), encoding='utf-8'):
        m = re.match(r'\s*GEMINI_API_KEY\s*=\s*"?([^"\s]+)', line)
        if m:
            return m.group(1)
    raise SystemExit('.env.local에 GEMINI_API_KEY가 없다')


def call(path, key, body=None):
    req = urllib.request.Request(f'{API}/{path}', data=None if body is None else json.dumps(body).encode(),
                                 headers={'x-goog-api-key': key, 'Content-Type': 'application/json'})
    for attempt in range(5):
        try:
            with urllib.request.urlopen(req, timeout=180) as r:
                return json.load(r)
        except urllib.error.HTTPError as e:
            msg = e.read().decode(errors='replace')[:300]
            if e.code in (429, 500, 503) and attempt < 4:
                time.sleep(10 * (attempt + 1))
                continue
            raise SystemExit(f'Gemini API {e.code}: {msg}')
    raise SystemExit('Gemini API 재시도 실패')


def image_models(key):
    out, token = [], ''
    while True:
        r = call('models?pageSize=200' + (f'&pageToken={token}' if token else ''), key)
        out += [m for m in r.get('models', []) if 'image' in m['name'] and 'generateContent' in m.get('supportedGenerationMethods', [])]
        token = r.get('nextPageToken')
        if not token:
            return out


def scene(e):
    en = e['translations']['en']
    kw, label, cat = e['keyword'], en['label'], e['category']
    if cat == 'transit':
        where = 'inside or at the entrance of a Korean subway station, airport or bus terminal'
        sign = 'a wayfinding sign panel'
    elif cat == 'info':
        where = 'on a street, building wall, door or public facility in Korea'
        sign = 'a notice or information sign'
    elif cat == 'medical':
        where = 'on the facade of a small clinic or pharmacy building in a Korean neighborhood'
        sign = 'a shop signboard'
    else:
        where = 'on a small shop in a typical Korean neighborhood street'
        sign = 'a shop signboard above the entrance'
    return (
        f'A realistic smartphone photo taken in South Korea: {sign} {where}. '
        f'The sign shows only the Korean word "{kw}" in large, clear, correctly spelled Hangul letters '
        f'(meaning: {label}). Write exactly "{kw}" with no other Korean, no English, no numbers, '
        'no brand names and no logos anywhere in the image. No readable people faces, no car license plates. '
        'Daytime natural light, eye-level, slightly angled, the sign fills about a third of the frame, '
        'realistic textures and surroundings, 4:3 landscape.'
    )


def generate(key, model, prompt):
    body = {'contents': [{'parts': [{'text': prompt}]}],
            'generationConfig': {'responseModalities': ['IMAGE'], 'imageConfig': {'aspectRatio': '4:3'}}}
    r = call(f'{model}:generateContent', key, body)
    for c in r.get('candidates', []):
        for p in c.get('content', {}).get('parts', []):
            data = (p.get('inlineData') or p.get('inline_data') or {}).get('data')
            if data:
                return base64.b64decode(data)
    return None


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--list-models', action='store_true')
    ap.add_argument('--only')
    ap.add_argument('--limit', type=int)
    ap.add_argument('--tries', type=int, default=3)
    ap.add_argument('--dry-run', action='store_true')
    ap.add_argument('--no-build', action='store_true')
    a = ap.parse_args()

    entries = json.load(open(os.path.join(ROOT, 'app/assets/pack/entries.json'), encoding='utf-8'))['entries']
    yml_path = os.path.join(ROOT, 'content/images/images.yaml')
    yml = open(yml_path, encoding='utf-8').read()
    drawn = {m.group(1) for m in re.finditer(r'^- id: img_(\S+)_1\n(?:  .*\n)*?  source: drawn$', yml, re.M)}
    only = set(a.only.split(',')) if a.only else None
    todo = [e for e in entries if e['id'] in drawn and e.get('matchType') != 'brand' and (not only or e['id'] in only)]
    if a.limit:
        todo = todo[:a.limit]
    if a.dry_run:
        for e in todo:
            print(e['id'], '→', scene(e))
        print(f'{len(todo)}장 예정')
        return

    key = env_key()
    if a.list_models:
        for m in image_models(key):
            print(m['name'], '-', m.get('displayName', ''))
        return
    model = os.environ.get('GEMINI_IMAGE_MODEL')
    if not model:
        names = [m['name'] for m in image_models(key)]
        if not names:
            raise SystemExit('이미지 생성 모델이 없다(--list-models로 확인)')
        model = sorted(names, key=lambda n: ('preview' in n, n))[0]
    elif not model.startswith('models/'):
        model = 'models/' + model
    print(f'모델: {model}, 대상 {len(todo)}장')

    from replace_photo import find_box, norm  # OCR(Vision)와 글자 정규화는 실사진 교체 도구와 같은 것을 쓴다
    os.makedirs(RAW, exist_ok=True)
    made, kept, calls = [], [], 0
    for e in todo:
        eid, kw = e['id'], e['keyword']
        keys = [k for k in [norm(kw)] + [norm(x) for x in e.get('aliases') or []] if len(k) >= 2] or [norm(kw)]
        raw, box = os.path.join(RAW, f'{eid}.png'), None
        for _ in range(a.tries):
            img = generate(key, model, scene(e))
            calls += 1
            if not img:
                continue
            open(raw, 'wb').write(img)
            box = find_box(raw, keys)
            if box:
                break
        if not box:
            kept.append(eid)
            print(f'✗ {eid}({kw}): 글자가 맞게 안 나와 그림 유지')
            continue
        dst = os.path.join(ROOT, 'content/images', f'{eid}_ai.webp')
        subprocess.run(['cwebp', '-quiet', '-q', '45', '-m', '6', '-metadata', 'none', '-resize', '720', '0', raw, '-o', dst], check=True)
        rec = re.search(r'^- id: img_' + re.escape(eid) + r'_1\n(?:  .*\n)*', yml, re.M)
        new = '\n'.join([f'- id: img_{eid}_1', f'  file: {eid}_ai.webp', '  source: ai', '  license: own',
                         '  author: "Ganpan"', '  attribution: "AI-generated image (Google Gemini) · real photo coming soon"',
                         '  keywordBox: { x: %.3f, y: %.3f, w: %.3f, h: %.3f }' % (box['x'], box['y'], box['w'], box['h'])]) + '\n'
        yml = yml[:rec.start()] + new + yml[rec.end():]
        open(yml_path, 'w', encoding='utf-8').write(yml)  # 중간에 멈춰도 만든 것은 남게 한 장마다 저장
        try:
            os.remove(os.path.join(ROOT, 'content/images', f'{eid}_drawn.webp'))
        except FileNotFoundError:
            pass
        made.append(eid)
        print(f'✓ {eid}({kw}) {os.path.getsize(dst) / 1024:.0f}KB')
    print(f'AI 이미지 {len(made)}장, 그림 유지 {len(kept)}장, API 호출 {calls}번')
    if made and not a.no_build:
        subprocess.run(['dart', 'run', 'bin/ganpan_content.dart', 'build', '--out', '../../app/assets/pack'],
                       cwd=os.path.join(ROOT, 'content/tools'), check=True)


main()
