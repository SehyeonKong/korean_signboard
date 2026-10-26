"""그린 간판·AI 이미지(임시)를 실제 사진으로 바꾼다(PRD 9.2 v0.11, 설계서 12장).

사용:
  python3 tool/replace_photo.py <항목id> <사진> [--author 이름] [--license own|CC-BY-4.0|…] [--source-url URL] [--box x,y,w,h]
  python3 tool/replace_photo.py --inbox [--author 이름]     # content/photos_inbox/<항목id>.(jpg|jpeg|png|heic) 전부

하는 일:
  1. 사진 방향(EXIF)대로 돌리고, 긴 변 720px WebP(q50)로 줄이며 메타데이터(위치 등)를 지운다 → content/images/<id>.webp
  2. macOS Vision 글자 인식(tool/ocr.swift, 처음 실행 때 빌드)으로 키워드(또는 별칭) 위치를 찾아 keywordBox로. 못 찾으면 --box, 없으면 상자 없이.
  3. images.yaml의 img_<id>_1(그린 간판)을 실제 사진 기록으로 바꾼다. 그린 간판이 없으면 img_<id>_N으로 맨 앞에 더한다.
  4. 처리한 inbox 파일은 content/photos_inbox/done/으로 옮기고, 앱 내장 팩을 다시 만든다.
라이선스: 직접 찍은 사진은 own(기본). 다른 사람 사진은 허용 라이선스(CC0·CC BY·CC BY-SA·PD)와 --author·--source-url을 꼭 준다.
사람 얼굴·차 번호판이 보이면 흐리게 처리하고 넣는다(PRD 9.2).
"""
import argparse, glob, json, os, re, shutil, subprocess, sys, tempfile, unicodedata

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

LICENSES = {'own', 'CC0-1.0', 'PD', 'CC-BY-2.0', 'CC-BY-3.0', 'CC-BY-4.0', 'CC-BY-SA-2.0', 'CC-BY-SA-3.0', 'CC-BY-SA-4.0'}
OCR_SRC = os.path.join(ROOT, 'tool/ocr.swift')
OCR_BIN = os.path.join(ROOT, 'tool/.bin/ocr')

def norm(s):
    return re.sub(r'[^0-9A-Za-z가-힣]', '', unicodedata.normalize('NFC', s)).upper()

def ocr(path):
    if not os.path.exists(OCR_BIN) or os.path.getmtime(OCR_BIN) < os.path.getmtime(OCR_SRC):
        os.makedirs(os.path.dirname(OCR_BIN), exist_ok=True)
        subprocess.run(['swiftc', '-O', OCR_SRC, '-o', OCR_BIN], check=True)
    out = subprocess.run([OCR_BIN, path], capture_output=True, text=True, timeout=300).stdout
    return [json.loads(l) for l in out.splitlines() if l.startswith('{')]

def find_box(path, keys):
    best = None
    for ln in ocr(path):
        t = norm(ln.get('text') or '')
        for k in keys:
            i = t.find(k)
            if i < 0 or (ln.get('conf') or 0) < 0.3:
                continue
            L, pad = max(1, len(t)), 0.15 * ln['h']
            b = {'x': max(0.0, ln['x'] + ln['w'] * i / L - pad / 2), 'y': max(0.0, ln['y'] - pad),
                 'w': ln['w'] * len(k) / L + pad, 'h': ln['h'] + 2 * pad}
            b['w'], b['h'] = min(b['w'], 1 - b['x']), min(b['h'], 1 - b['y'])
            if best is None or ln['h'] > best[1]:
                best = (b, ln['h'])
    return best[0] if best else None

def entry_info(eid):
    for f in glob.glob(os.path.join(ROOT, 'content/entries/*.yaml')):
        t = open(f, encoding='utf-8').read()
        m = re.search(r'^- id: ' + re.escape(eid) + r'$', t, re.M)
        if not m:
            continue
        nxt = re.search(r'^- id: ', t[m.end():], re.M)
        end = m.end() + (nxt.start() if nxt else len(t) - m.end())
        block = t[m.start():end]
        kw = re.search(r'^  keyword: "?([^"\n]+)"?$', block, re.M).group(1)
        al = re.search(r'^  aliases: \[(.*)\]$', block, re.M)
        aliases = [a.strip().strip('"') for a in al.group(1).split(',')] if al and al.group(1).strip() else []
        imgs = re.search(r'^  images: \[(.*)\]$', block, re.M).group(1)
        return f, m.start(), end, kw, aliases, [i.strip() for i in imgs.split(',') if i.strip()]
    raise SystemExit(f'항목 {eid}이(가) content/entries에 없다')

def yq(s):
    return '"' + s.replace('\\', '\\\\').replace('"', '\\"') + '"'

def replace(eid, photo, author, license, source_url, box_arg):
    if license not in LICENSES:
        raise SystemExit(f'라이선스 {license}는 허용 목록({", ".join(sorted(LICENSES))})에 없다')
    if license != 'own' and (not author or not source_url):
        raise SystemExit('다른 사람 사진은 --author와 --source-url이 필요하다')
    f, start, end, kw, aliases, imgs = entry_info(eid)
    tmp = tempfile.mkdtemp()
    src = os.path.join(tmp, 'in.jpg')
    if photo.lower().endswith('.heic'):
        subprocess.run(['sips', '-s', 'format', 'jpeg', photo, '--out', src], check=True, capture_output=True)
        photo = src
    sys.path.append(os.path.expanduser('~/Library/Python/3.9/lib/python/site-packages'))
    from PIL import Image, ImageOps  # 사진 교체 때만(find_box·norm만 쓰는 도구는 PIL 없이 불러 쓴다)
    im = ImageOps.exif_transpose(Image.open(photo)).convert('RGB')
    im.save(src, quality=95)
    box = None
    if box_arg:
        x, y, w, h = map(float, box_arg.split(','))
        box = {'x': x, 'y': y, 'w': w, 'h': h}
    else:
        box = find_box(src, [k for k in [norm(kw)] + [norm(a) for a in aliases] if len(k) >= 2])
    dst = os.path.join(ROOT, 'content/images', f'{eid}.webp')
    rw, rh = (720, 0) if im.width >= im.height else (0, 720)
    subprocess.run(['cwebp', '-quiet', '-q', '50', '-m', '6', '-metadata', 'none', '-resize', str(rw), str(rh), src, '-o', dst], check=True)

    yml_path = os.path.join(ROOT, 'content/images/images.yaml')
    yml = open(yml_path, encoding='utf-8').read()
    rec = [f'- id: IMGID', f'  file: {eid}.webp', f'  source: {"own" if license == "own" else "cc"}', f'  license: {license}']
    if author:
        rec.append(f'  author: {yq(author)}')
    if source_url:
        rec.append(f'  sourceUrl: {yq(source_url)}')
    if box:
        rec.append('  keywordBox: { x: %.3f, y: %.3f, w: %.3f, h: %.3f }' % (box['x'], box['y'], box['w'], box['h']))
    drawn = re.search(r'^- id: (img_' + re.escape(eid) + r'_\d+)\n(?:  .*\n)*?  source: (?:drawn|ai|edited)\n(?:  .*\n)*', yml, re.M)
    if drawn:
        img_id = drawn.group(1)
        old_file = re.search(r'^  file: (\S+)$', drawn.group(0), re.M).group(1)
        yml = yml[:drawn.start()] + '\n'.join(rec).replace('IMGID', img_id) + '\n' + yml[drawn.end():]
        try:
            os.remove(os.path.join(ROOT, 'content/images', old_file))
        except FileNotFoundError:
            pass
        new_imgs = [img_id] + [i for i in imgs if i != img_id]
    else:
        n = 1
        while f'id: img_{eid}_{n}\n' in yml:
            n += 1
        img_id = f'img_{eid}_{n}'
        yml = yml.rstrip('\n') + '\n' + '\n'.join(rec).replace('IMGID', img_id) + '\n'
        new_imgs = [img_id] + imgs
    open(yml_path, 'w', encoding='utf-8').write(yml)
    t = open(f, encoding='utf-8').read()
    block = re.sub(r'^  images: \[.*\]$', f'  images: [{", ".join(new_imgs)}]', t[start:end], count=1, flags=re.M)
    open(f, 'w', encoding='utf-8').write(t[:start] + block + t[end:])
    kb = os.path.getsize(dst) / 1024
    print(f'✓ {eid}: {img_id} ← {os.path.basename(photo)} ({kb:.0f}KB, 키워드 상자 {"있음" if box else "없음 — --box로 줄 수 있음"})')

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('entry', nargs='?')
    ap.add_argument('photo', nargs='?')
    ap.add_argument('--inbox', action='store_true')
    ap.add_argument('--author', default=os.environ.get('GANPAN_PHOTO_AUTHOR'))
    ap.add_argument('--license', default='own')
    ap.add_argument('--source-url')
    ap.add_argument('--box')
    ap.add_argument('--no-build', action='store_true')
    a = ap.parse_args()
    if a.inbox:
        inbox = os.path.join(ROOT, 'content/photos_inbox')
        files = sorted(p for p in glob.glob(os.path.join(inbox, '*')) if os.path.isfile(p)
                       and p.lower().rsplit('.', 1)[-1] in ('jpg', 'jpeg', 'png', 'heic'))
        if not files:
            raise SystemExit('content/photos_inbox/에 <항목id>.jpg 사진이 없다')
        os.makedirs(os.path.join(inbox, 'done'), exist_ok=True)
        for p in files:
            replace(os.path.basename(p).rsplit('.', 1)[0], p, a.author, a.license, a.source_url, None)
            shutil.move(p, os.path.join(inbox, 'done', os.path.basename(p)))
    elif a.entry and a.photo:
        replace(a.entry, a.photo, a.author, a.license, a.source_url, a.box)
    else:
        ap.print_help()
        return
    if not a.no_build:
        subprocess.run(['dart', 'run', 'bin/ganpan_content.dart', 'build', '--out', '../../app/assets/pack'],
                       cwd=os.path.join(ROOT, 'content/tools'), check=True)

if __name__ == '__main__':
    main()
