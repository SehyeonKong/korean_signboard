"""그린 간판(임시)을 '실제 거리 사진 + 간판 글자만 바꾼 사진'으로 바꾼다(PRD 9.2 v1.0.1, 그 간판 실사진을 구할 때까지).

사용:
  python3 tool/swap_signs.py sheet <풀 폴더> <출력 폴더>      # 후보 배경마다 시험 글자로 바꿔 본 대조표(사람·Claude가 눈으로 고름)
  python3 tool/swap_signs.py make <풀 폴더> <plan.json> [--only id,id] [--no-build]

풀 폴더 = 위키미디어 공용 사진 모음(pool.jsonl: 제목·라이선스·저작자·페이지, pool/<n>.jpg, ocr*.jsonl: Vision 글자 위치).
plan.json = [{"entry": 항목 id, "n": 사진 번호, "line": 바꿀 글자 줄 번호(생략하면 가장 큰 한글 줄), "font": "gothic"|"myungjo"}].

하는 일(make):
  1. 사진의 간판 글자(와 다른 한글 줄)를 지운다. 판이 고르면 글자 아닌 화소로 맞춘 2차 곡면으로, 질감이 있으면 인페인트로 메운다.
  2. 원래 글자 색으로 카드 키워드를 같은 자리에 쓴다(배경 밝기 변화·노이즈·흐림을 맞춤).
  3. 간판이 화면 가운데쯤 오게 4:3으로 잘라 긴 변 720px WebP(q50) → content/images/<id>_ed.webp
  4. images.yaml의 drawn/ai 기록을 source edited(원작 라이선스·저작자·페이지, 출처 문구의 '글자 수정' 표시는 팩 빌드가 붙인다)로 바꾸고,
     keywordBox = 새 글자 위치. Vision으로 키워드가 읽히는지 확인하고, 안 읽히면 그 항목은 그대로 둔다.
CC BY·CC BY-SA·CC0·PD만 쓴다(SA는 바꾼 사진도 같은 라이선스로 표시). 나중에 그 간판 실사진은 tool/replace_photo.py가 바꾼다.
"""
import argparse, json, os, re, subprocess, sys, tempfile
import numpy as np, cv2

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'tool'))
CHROME = os.environ.get('CHROME') or next((p for p in [
    '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
    '/Users/Shared/Previously Relocated Items 1/Security/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
] if os.path.exists(p)), None)
FONTS = {'gothic': ("'Apple SD Gothic Neo'", 800), 'myungjo': ("'AppleMyungjo'", 700)}
LICENSES = {'CC0-1.0', 'PD', 'CC-BY-2.0', 'CC-BY-2.5', 'CC-BY-3.0', 'CC-BY-4.0', 'CC-BY-SA-2.0', 'CC-BY-SA-2.5', 'CC-BY-SA-3.0', 'CC-BY-SA-4.0'}
TMP = tempfile.mkdtemp()
CACHE = os.environ.get('SWAP_CACHE') or os.path.join(tempfile.gettempdir(), 'ganpan_swap_masks')
os.makedirs(CACHE, exist_ok=True)


def load_pool(pool):
    rows = [json.loads(l) for l in open(os.path.join(pool, 'pool.jsonl'), encoding='utf-8')]
    ocr = {}
    for f in sorted(os.listdir(pool)):
        if f.startswith('ocr') and f.endswith('.jsonl'):
            for l in open(os.path.join(pool, f), encoding='utf-8'):
                d = json.loads(l)
                ocr.setdefault(d['n'], d['lines'])
    return rows, ocr


def hangul(t):
    return re.search('[가-힣]', t) is not None


def main_line(lines):
    hs = [i for i, l in enumerate(lines) if hangul(l['text'])]
    return max(hs, key=lambda i: lines[i]['h'] * lines[i]['w']) if hs else None


_masks = {}
def text_mask(kw, font):
    """키워드를 흰 글자/검은 바탕으로 그려 0~1 알파로(헤드리스 크롬, 한글 글꼴)."""
    if (kw, font) in _masks:
        return _masks[(kw, font)]
    cache = os.path.join(CACHE, f'{font}_{kw}.png')
    if os.path.exists(cache):
        _masks[(kw, font)] = cv2.imread(cache, 0).astype(np.float32) / 255
        return _masks[(kw, font)]
    fam, wt = FONTS[font]
    p, png = os.path.join(TMP, 'tm.html'), os.path.join(TMP, 'tm.png')
    open(p, 'w', encoding='utf-8').write(
        f'<html><body style="margin:0;background:#000"><div style="font:{wt} 300px {fam};color:#fff;white-space:nowrap;'
        f'line-height:1;padding:40px;display:inline-block">{kw}</div></body></html>')
    subprocess.run([CHROME, '--headless=new', '--disable-gpu', '--hide-scrollbars', '--force-device-scale-factor=1',
                    '--window-size=3600,420', f'--screenshot={png}', 'file://' + p], check=True, capture_output=True, timeout=60)
    m = cv2.imread(png, 0).astype(np.float32) / 255
    ys, xs = np.where(m > 0.1)
    _masks[(kw, font)] = m[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    cv2.imwrite(cache, (_masks[(kw, font)] * 255).astype(np.uint8))
    return _masks[(kw, font)]


def two_colors(roi):
    px = roi.reshape(-1, 3).astype(np.float32)
    _, lab, cen = cv2.kmeans(px, 2, None, (cv2.TERM_CRITERIA_EPS + cv2.TERM_CRITERIA_MAX_ITER, 20, 0.5), 3, cv2.KMEANS_PP_CENTERS)
    cnt = np.bincount(lab.ravel(), minlength=2)
    return (cen[0], cen[1]) if cnt[0] >= cnt[1] else (cen[1], cen[0])  # (바탕, 글자)


def line_px(l, W, H, pad):
    x, y, w, h = l['x'] * W, l['y'] * H, l['w'] * W, l['h'] * H
    return max(0, int(x - h * pad)), max(0, int(y - h * pad)), min(W, int(x + w + h * pad)), min(H, int(y + h * (1 + pad)))


def swap(img, lines, li, kw, font='gothic', seed=0, flip=False, hue=0):
    """img(BGR)의 lines[li] 글자를 kw로 바꾼 (사진, 글자 상자 px, 판 고름 여부).
    같은 배경을 여러 항목이 쓸 때 좌우 뒤집기(flip)·간판 판 색 돌리기(hue, 도)로 달라 보이게 한다."""
    if flip:
        img = cv2.flip(img, 1)
        lines = [dict(l, x=1 - l['x'] - l['w']) for l in lines]
    H, W = img.shape[:2]
    mask = np.zeros((H, W), np.uint8)
    main = None
    for i, l in enumerate(lines):
        if i != li and not flip and not (hangul(l['text']) or re.search(r'[^\W\d_]{2,}', l['text'])):
            continue  # 숫자(전화번호·가격)는 남긴다 — 영어·한자 등 글자는 뜻을 알려 주니 지운다
        x0, y0, x1, y1 = line_px(l, W, H, 0.15)
        roi = img[y0:y1, x0:x1]
        if roi.shape[0] < 4 or roi.shape[1] < 4:
            continue
        bgc, inkc = two_colors(roi)
        f = roi.astype(np.float32)
        m = (np.linalg.norm(f - inkc, axis=2) < np.linalg.norm(f - bgc, axis=2)).astype(np.uint8) * 255
        m = cv2.dilate(m, np.ones((3, 3), np.uint8), iterations=max(2, int((y1 - y0) * 0.06)))
        mask[y0:y1, x0:x1] = np.maximum(mask[y0:y1, x0:x1], m)
        if i == li:
            main = (bgc, inkc, (x0, y0, x1, y1))
    if main is None:
        return None
    k = 4
    small = cv2.inpaint(cv2.resize(img, (W // k, H // k), interpolation=cv2.INTER_AREA),
                        cv2.resize(mask, (W // k, H // k), interpolation=cv2.INTER_NEAREST), 5, cv2.INPAINT_TELEA)
    filled = cv2.resize(small, (W, H), interpolation=cv2.INTER_CUBIC).astype(np.float32) * 0.75 \
        + cv2.inpaint(img, mask, 3, cv2.INPAINT_TELEA).astype(np.float32) * 0.25
    bgc, inkc, (bx0, by0, bx1, by1) = main
    pad = int((by1 - by0) * 0.25)
    X0, Y0, X1, Y1 = max(0, bx0 - pad), max(0, by0 - pad), min(W, bx1 + pad), min(H, by1 + pad)
    roi = img[Y0:Y1, X0:X1].astype(np.float32)
    good = (mask[Y0:Y1, X0:X1] == 0) & (np.linalg.norm(roi - bgc, axis=2) < 45)
    yy, xx = np.mgrid[Y0:Y1, X0:X1].astype(np.float32)
    xn, yn = (xx - X0) / max(1, X1 - X0), (yy - Y0) / max(1, Y1 - Y0)
    A = np.stack([np.ones_like(xn), xn, yn, xn * xn, yn * yn, xn * yn], -1)
    flat = False
    if good.sum() > 200:
        coef, *_ = np.linalg.lstsq(A[good], roi[good], rcond=None)
        plane = A @ coef
        if np.median(np.linalg.norm(roi[good] - plane[good], axis=1)) < 14:  # 고른 판
            flat = True
            filled[Y0:Y1, X0:X1] = np.where(mask[Y0:Y1, X0:X1, None] > 0, plane, filled[Y0:Y1, X0:X1])
    rng = np.random.default_rng(seed)
    hp = img.astype(np.float32) - cv2.GaussianBlur(img, (0, 0), 1.5).astype(np.float32)
    grain = float(1.4826 * np.median(np.abs(hp)))  # 사진 결(가장자리에 휘둘리지 않게 중앙값)
    mf = cv2.GaussianBlur(mask.astype(np.float32) / 255, (0, 0), 1.2)[:, :, None]
    base = img * (1 - mf) + filled * mf + rng.normal(0, grain, img.shape) * mf
    # 간판 판의 가로 범위: 글자 줄 높이에서 바탕색이 이어지는 데까지(색 돌리기 전에 잰다)
    band = np.clip(base[by0:by1], 0, 255)
    same = (np.linalg.norm(band - bgc, axis=2) < 40).mean(0) > 0.6
    pl, pr = bx0, bx1
    while pl > 0 and same[pl - 1]:
        pl -= 1
    while pr < W and same[pr]:
        pr += 1
    if hue:
        # 간판 판(바탕색에 가까운 화소, 지운 자리 포함)의 색상만 돌린다. 판이 무채색이면 글자 색을 돌린다
        hsv_bg = cv2.cvtColor(np.uint8([[bgc]]), cv2.COLOR_BGR2HSV)[0, 0]
        if hsv_bg[1] > 50:
            reg = np.zeros((H, W), np.float32)
            sub = np.clip(base[Y0:Y1, X0:X1], 0, 255).astype(np.float32)
            reg[Y0:Y1, X0:X1] = (np.linalg.norm(sub - bgc, axis=2) < 60).astype(np.float32)
            reg = cv2.GaussianBlur(reg, (0, 0), 1.5)[:, :, None]
            hsv = cv2.cvtColor(np.clip(base, 0, 255).astype(np.uint8), cv2.COLOR_BGR2HSV).astype(np.int32)
            hsv[..., 0] = (hsv[..., 0] + hue // 2) % 180
            turned = cv2.cvtColor(hsv.astype(np.uint8), cv2.COLOR_HSV2BGR).astype(np.float32)
            base = base * (1 - reg) + turned * reg
        else:
            hsv_ink = cv2.cvtColor(np.uint8([[inkc]]), cv2.COLOR_BGR2HSV)[0, 0].astype(np.int32)
            if hsv_ink[1] > 50:
                hsv_ink[0] = (hsv_ink[0] + hue // 2) % 180
                inkc = cv2.cvtColor(hsv_ink.astype(np.uint8)[None, None], cv2.COLOR_HSV2BGR)[0, 0].astype(np.float32)
    # 새 글자: 원래 줄 높이의 78%, 간판 판을 넘지 않게
    tm = text_mask(kw, font)
    bw, bh = bx1 - bx0, by1 - by0
    pw = max(bw, (pr - pl) * 0.9)
    th = bh * 0.78
    tw = tm.shape[1] * th / tm.shape[0]
    if tw > pw:
        th *= pw / tw
        tw = pw
    cxp = (bx0 + bx1) / 2 if pr - pl < tw else min(max((bx0 + bx1) / 2, pl + tw / 2), pr - tw / 2)  # 판 안에 오게
    tmr = cv2.GaussianBlur(cv2.resize(tm, (max(1, int(tw)), max(1, int(th))), interpolation=cv2.INTER_AREA), (0, 0), max(0.5, th / 160))
    ox, oy = int(cxp - tw / 2), int((by0 + by1) / 2 - th / 2)
    a = np.zeros((H, W), np.float32)
    ys, xs = slice(max(0, oy), min(H, oy + tmr.shape[0])), slice(max(0, ox), min(W, ox + tmr.shape[1]))
    a[ys, xs] = tmr[ys.start - oy:ys.stop - oy, xs.start - ox:xs.stop - ox]
    lum = cv2.GaussianBlur(base.mean(2).astype(np.float32), (0, 0), max(1, bh * 0.3)) / max(1.0, float(bgc.mean()))
    ink = inkc[None, None, :] * np.clip(lum, 0.6, 1.4)[:, :, None]
    out = base * (1 - a[:, :, None]) + ink * a[:, :, None] + rng.normal(0, grain * 0.8, img.shape) * a[:, :, None]
    return np.clip(out, 0, 255).astype(np.uint8), (ox, oy, int(tw), int(th)), flat


def crop43(img, box, frac=0.5):
    """글자 상자가 화면 너비의 약 frac이 되게, 가운데 오게 4:3으로 자른다."""
    H, W = img.shape[:2]
    x, y, w, h = box
    cw = min(W, max(w / frac, h * 7), H * 4 / 3)
    ch = cw * 3 / 4
    if ch > H:
        ch, cw = H, H * 4 / 3
    cx = min(max(x + w / 2, cw / 2), W - cw / 2)
    cy = min(max(y + h / 2 + ch * 0.12, ch / 2), H - ch / 2)  # 간판은 위쪽 1/3쯤에
    x0, y0 = int(cx - cw / 2), int(cy - ch / 2)
    c = img[y0:y0 + int(ch), x0:x0 + int(cw)]
    return c, ((x - x0) / c.shape[1], (y - y0) / c.shape[0], w / c.shape[1], h / c.shape[0])


def sheet(pool, out):
    rows, ocr = load_pool(pool)
    os.makedirs(out, exist_ok=True)
    tiles, idx = [], []
    for n in sorted(ocr):
        r = rows[n]
        f = os.path.join(pool, 'pool', f'{n}.jpg')
        if r['license'] not in LICENSES or not os.path.exists(f):
            continue
        lines = ocr[n]
        li = main_line(lines)
        if li is None or lines[li]['h'] < 0.05 or lines[li]['conf'] < 0.5:
            continue
        img = cv2.imread(f)
        got = swap(img, lines, li, '간판글자', seed=n)
        if not got:
            continue
        ph, box, flat = got
        c, _ = crop43(ph, box)
        t = cv2.resize(c, (400, 300))
        cv2.rectangle(t, (0, 0), (120, 26), (0, 0, 0), -1)
        cv2.putText(t, f'{n}{"F" if flat else ""}', (4, 20), cv2.FONT_HERSHEY_SIMPLEX, 0.65, (255, 255, 255), 2)
        tiles.append(t)
        idx.append(n)
    for s in range(0, len(tiles), 12):
        part = tiles[s:s + 12] + [np.zeros((300, 400, 3), np.uint8)] * (12 - len(tiles[s:s + 12]))
        cv2.imwrite(os.path.join(out, f'sheet_{s // 12:02d}.jpg'),
                    np.vstack([np.hstack(part[i:i + 4]) for i in (0, 4, 8)]), [cv2.IMWRITE_JPEG_QUALITY, 80])
    print(f'후보 {len(idx)}장, 대조표 {(len(tiles) + 11) // 12}장 → {out}')


def make(pool, plan_path, only, build):
    from replace_photo import find_box, norm  # Vision 글자 확인은 실사진 교체 도구와 같은 것
    rows, ocr = load_pool(pool)
    plan = json.load(open(plan_path, encoding='utf-8'))
    entries = {e['id']: e for e in json.load(open(os.path.join(ROOT, 'app/assets/pack/entries.json'), encoding='utf-8'))['entries']}
    yml_path = os.path.join(ROOT, 'content/images/images.yaml')
    yml = open(yml_path, encoding='utf-8').read()
    made, kept = [], []
    for p in plan:
        eid = p['entry']
        if only and eid not in only:
            continue
        e, n = entries[eid], p['n']
        r, lines = rows[n], ocr[n]
        assert r['license'] in LICENSES, (eid, r['license'])
        li = p.get('line', main_line(lines))
        got = swap(cv2.imread(os.path.join(pool, 'pool', f'{n}.jpg')), lines, li, e['keyword'], p.get('font', 'gothic'), seed=n,
                   flip=p.get('flip', False), hue=p.get('hue', 0))
        if not got:
            kept.append(eid)
            print(f'✗ {eid}: 사진 {n}에 바꿀 글자 줄이 없다')
            continue
        c, box = crop43(got[0], got[1], p.get('frac', 0.5))
        c = cv2.resize(c, (720, 540), interpolation=cv2.INTER_AREA)
        tmp = os.path.join(TMP, f'{eid}.png')
        cv2.imwrite(tmp, c)
        keys = [k for k in [norm(e['keyword'])] if k] or [e['keyword']]
        if not find_box(tmp, keys):
            kept.append(eid)
            print(f'✗ {eid}({e["keyword"]}): 바꾼 글자가 안 읽혀 그대로 둠')
            continue
        dst = os.path.join(ROOT, 'content/images', f'{eid}_ed.webp')
        subprocess.run(['cwebp', '-quiet', '-q', '50', '-m', '6', '-metadata', 'none', tmp, '-o', dst], check=True)
        rec = re.search(r'^- id: img_' + re.escape(eid) + r'_1\n(?:  .*\n)*', yml, re.M)
        if not rec or not re.search(r'^  source: (?:drawn|ai|edited)$', rec.group(0), re.M):
            kept.append(eid)
            print(f'✗ {eid}: 바꿀 drawn/ai 기록이 없다')
            continue
        lic = r['license']
        author = re.sub(r'\s+', ' ', re.sub(r'<[^>]+>', '', r.get('artist') or '')).strip() or 'Wikimedia Commons'
        # 위키미디어 작가 칸 정리: 'myself (User:X)' → X, 'by X' → X
        author = re.sub(r'^myself \(User:(.+)\)$', r'\1', author)
        author = re.sub(r'^by ', '', author, flags=re.I)
        new = '\n'.join([f'- id: img_{eid}_1', f'  file: {eid}_ed.webp', '  source: edited', f'  license: {lic}',
                         f'  author: {json.dumps(author, ensure_ascii=False)}', f'  sourceUrl: {json.dumps(r["page"])}',
                         '  keywordBox: { x: %.3f, y: %.3f, w: %.3f, h: %.3f }' % tuple(max(0.0, min(1.0, v)) for v in box)]) + '\n'
        yml = yml[:rec.start()] + new + yml[rec.end():]
        for old in (f'{eid}_drawn.webp', f'{eid}_ai.webp'):
            try:
                os.remove(os.path.join(ROOT, 'content/images', old))
            except FileNotFoundError:
                pass
        made.append(eid)
    open(yml_path, 'w', encoding='utf-8').write(yml)
    sizes = [os.path.getsize(os.path.join(ROOT, 'content/images', f'{i}_ed.webp')) for i in made]
    print(f'글자 바꾼 사진 {len(made)}장' + (f'(평균 {sum(sizes) / len(sizes) / 1024:.0f}KB)' if sizes else '') + f', 그대로 {len(kept)}장')
    if made and build:
        subprocess.run(['dart', 'run', 'bin/ganpan_content.dart', 'build', '--out', '../../app/assets/pack'],
                       cwd=os.path.join(ROOT, 'content/tools'), check=True)


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('cmd', choices=['sheet', 'make'])
    ap.add_argument('pool')
    ap.add_argument('arg')
    ap.add_argument('--only')
    ap.add_argument('--no-build', action='store_true')
    a = ap.parse_args()
    if a.cmd == 'sheet':
        sheet(a.pool, a.arg)
    else:
        make(a.pool, a.arg, set(a.only.split(',')) if a.only else None, not a.no_build)
