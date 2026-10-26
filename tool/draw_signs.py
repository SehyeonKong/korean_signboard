"""사진이 없는 항목에 임시 '그린 간판'을 만든다(PRD 9.2 v0.11: 실사진을 구할 때까지).

- prototype/images/signs/<id>.svg가 있으면 그것을 쓰되 영어 줄(두 번째 <text>)은 지운다(앞면 질문의 답이 보이지 않게).
- 없으면 카테고리별 틀(가게 간판·역 안내판·안내문·병원·프랜차이즈 띠)로 새로 그린다. 실제 상표 로고는 흉내 내지 않는다.
- design/signs/<id>.svg(원본) → 헤드리스 Chrome으로 800×600 PNG → cwebp q50 720px → content/images/<id>_drawn.webp
- content/images/images.yaml에 img_<id>_1(source drawn, license own, keywordBox = 글자 위치), 항목 YAML images 칸 채움.
사용: python3 tool/draw_signs.py [--only id,id]
"""
import glob, hashlib, json, os, re, subprocess, sys, tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CHROME = os.environ.get('CHROME') or next((p for p in [
    '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
    '/Users/Shared/Previously Relocated Items 1/Security/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
] if os.path.exists(p)), None)
FONT = 'Apple SD Gothic Neo,Noto Sans KR,Malgun Gothic,sans-serif'
W, H = 800, 600

def esc(s):
    return s.replace('&', '&amp;').replace('<', '&lt;').replace('>', '&gt;')

def text_width(s, fs):
    return sum(fs * (0.98 if '가' <= c <= '힣' else 0.32 if c == ' ' else 0.6) for c in s)

def pick(seq, key):
    return seq[int(hashlib.md5(key.encode()).hexdigest(), 16) % len(seq)]

def fit(s, maxw, start):
    fs = start
    while fs > 30 and text_width(s, fs) > maxw:
        fs -= 2
    return fs

def kw_text(s, cx, base, fs, fill):
    return (f'<text x="{cx}" y="{base}" font-family="{FONT}" font-size="{fs}" font-weight="800" fill="{fill}" '
            f'text-anchor="middle">{esc(s)}</text>')

def box_of(s, cx, base, fs):
    w = text_width(s, fs)
    x0, y0 = cx - w / 2 - fs * 0.15, base - fs * 0.9
    return {'x': x0 / W, 'y': y0 / H, 'w': (w + fs * 0.3) / W, 'h': fs * 1.15 / H}

def storefront(e, palette):
    bg, wall, board, ink, awn = palette
    kw = e['keyword']
    fs = fit(kw, 560, 120)
    cx, base = 400, 150 + fs * 0.36
    awning = ''.join(f'<rect x="{110 + i * 58}" y="250" width="29" height="44" fill="{awn}"/>' for i in range(10))
    svg = (f'<rect width="{W}" height="{H}" fill="{bg}"/><rect x="80" y="40" width="640" height="560" fill="{wall}"/>'
           f'<rect x="100" y="70" width="600" height="170" rx="10" fill="{board}"/>'
           f'<rect x="110" y="250" width="580" height="44" fill="#FFFFFF" opacity="0.85"/>{awning}'
           f'<rect x="140" y="320" width="200" height="280" fill="#2C3E50" opacity="0.85"/>'
           f'<rect x="380" y="320" width="280" height="200" fill="#9CC3DA"/><rect x="380" y="520" width="280" height="80" fill="#5D6D7E"/>'
           f'<rect x="0" y="585" width="{W}" height="15" fill="#8A8F96"/>'
           + kw_text(kw, cx, base, fs, ink))
    return svg, box_of(kw, cx, base, fs)

def wayfinding(e, palette):
    bg, panel, ink = palette
    kw = e['keyword']
    fs = fit(kw, 470, 110)
    cx, base = 440, 250 + fs * 0.36
    svg = (f'<rect width="{W}" height="{H}" fill="{bg}"/><rect x="0" y="0" width="{W}" height="90" fill="#DADFE4"/>'
           f'<rect x="60" y="130" width="680" height="240" rx="18" fill="{panel}"/>'
           f'<path d="M110 250h70M150 212l40 38-40 38" stroke="{ink}" stroke-width="16" fill="none" stroke-linecap="round" stroke-linejoin="round"/>'
           f'<rect x="388" y="370" width="24" height="230" fill="#7B8186"/>'
           f'<rect x="0" y="560" width="{W}" height="40" fill="#B9BEC4"/>'
           + kw_text(kw, cx, base, fs, ink))
    return svg, box_of(kw, cx, base, fs)

def notice(e, palette):
    bg, plate, ink, accent = palette
    kw = e['keyword']
    fs = fit(kw, 500, 110)
    cx, base = 400, 280 + fs * 0.36
    svg = (f'<rect width="{W}" height="{H}" fill="{bg}"/>'
           f'<rect x="120" y="110" width="560" height="360" rx="14" fill="{plate}" stroke="{accent}" stroke-width="10"/>'
           f'<rect x="150" y="140" width="500" height="34" rx="6" fill="{accent}"/>'
           f'<rect x="200" y="380" width="400" height="12" rx="6" fill="{accent}" opacity="0.5"/>'
           f'<rect x="250" y="408" width="300" height="12" rx="6" fill="{accent}" opacity="0.35"/>'
           + kw_text(kw, cx, base, fs, ink))
    return svg, box_of(kw, cx, base, fs)

def clinic(e, palette):
    bg, wall, board, ink, cross = palette
    kw = e['keyword']
    fs = fit(kw, 440, 110)
    cx, base = 450, 160 + fs * 0.36
    svg = (f'<rect width="{W}" height="{H}" fill="{bg}"/><rect x="60" y="40" width="680" height="560" fill="{wall}"/>'
           f'<rect x="90" y="80" width="620" height="160" rx="10" fill="{board}"/>'
           f'<rect x="125" y="125" width="70" height="70" rx="8" fill="#FFFFFF"/>'
           f'<rect x="150" y="133" width="20" height="54" fill="{cross}"/><rect x="133" y="150" width="54" height="20" fill="{cross}"/>'
           + ''.join(f'<rect x="{100 + i * 150}" y="290" width="120" height="110" fill="#A9CCE3"/>' for i in range(4))
           + ''.join(f'<rect x="{100 + i * 150}" y="430" width="120" height="110" fill="#A9CCE3"/>' for i in range(4))
           + kw_text(kw, cx, base, fs, ink))
    return svg, box_of(kw, cx, base, fs)

def chain(e, palette):
    bg, band, ink = palette
    kw = e['keyword']
    fs = fit(kw, 600, 120)
    cx, base = 400, 175 + fs * 0.36
    svg = (f'<rect width="{W}" height="{H}" fill="{bg}"/><rect x="40" y="60" width="720" height="540" fill="#ECEFF1"/>'
           f'<rect x="40" y="90" width="720" height="170" fill="{band}"/>'
           f'<rect x="80" y="300" width="300" height="300" fill="#90A4AE"/><rect x="420" y="300" width="300" height="220" fill="#B3E5FC"/>'
           f'<rect x="420" y="520" width="300" height="80" fill="#78909C"/>'
           + kw_text(kw, cx, base, fs, ink))
    return svg, box_of(kw, cx, base, fs)

PALETTES = {
    'food': (storefront, [('#F6E7D8', '#E9D5C2', '#C0392B', '#FFFFFF', '#E74C3C'), ('#FDF2E9', '#E5D3B3', '#F4D03F', '#2C2C2C', '#D35400'),
                          ('#EAF2F8', '#D6CFC7', '#1E8449', '#FFFFFF', '#27AE60'), ('#FBEEE6', '#D7CCC8', '#6E2C00', '#FFF3E0', '#A04000')]),
    'services': (storefront, [('#EBF5FB', '#D5DBDB', '#1F618D', '#FFFFFF', '#2E86C1'), ('#F4F6F7', '#CACFD2', '#F8F9F9', '#1B2631', '#5D6D7E'),
                              ('#FEF9E7', '#E5E8E8', '#7D3C98', '#FFFFFF', '#A569BD')]),
    'transit': (wayfinding, [('#D6EAF8', '#00A84D', '#FFFFFF'), ('#E8F6F3', '#0052A4', '#FFFFFF'), ('#F2F3F4', '#1B2631', '#F7DC6F')]),
    'info': (notice, [('#E5E8E8', '#FFFFFF', '#1B2631', '#C0392B'), ('#D6EAF8', '#FDFEFE', '#1B4F72', '#2471A3'), ('#FEF5E7', '#FFFFFF', '#212F3D', '#F39C12')]),
    'medical': (clinic, [('#EAF2F8', '#E5E8E8', '#FFFFFF', '#117A65', '#16A085'), ('#F4F6F7', '#D5D8DC', '#1A5276', '#FFFFFF', '#E74C3C')]),
    'chain': (chain, [('#D6EAF8', '#E67E22', '#FFFFFF'), ('#E8F8F5', '#2E4053', '#F7DC6F'), ('#FDEDEC', '#922B21', '#FFFFFF'), ('#EAFAF1', '#1D8348', '#FFFFFF')]),
}

def from_prototype(e):
    p = os.path.join(ROOT, 'prototype/images/signs', f"{e['id']}.svg")
    if not os.path.exists(p):
        return None
    s = open(p, encoding='utf-8').read()
    texts = list(re.finditer(r'<text\b[^>]*>(.*?)</text>', s, re.S))
    if not texts:
        return None
    for t in texts[1:]:  # 영어 줄 등은 지운다
        s = s.replace(t.group(0), '')
    t0 = texts[0].group(0)
    get = lambda a: float(re.search(a + r'="([\d.]+)"', t0).group(1))
    kw = re.sub(r'<[^>]+>', '', texts[0].group(1))
    m = re.search(r'<svg[^>]*>(.*)</svg>', s, re.S)
    return m.group(1), box_of(kw, get('x'), get('y'), get('font-size'))

def svg_for(e):
    got = from_prototype(e)
    if got:
        return got
    fn, pals = PALETTES.get(e['category'], PALETTES['services'])
    return fn(e, pick(pals, e['id']))

def rasterize(svg_path, png_path):
    subprocess.run([CHROME, '--headless=new', '--disable-gpu', '--hide-scrollbars', '--force-device-scale-factor=1',
                    f'--window-size={W},{H}', f'--screenshot={png_path}', 'file://' + svg_path],
                   check=True, capture_output=True, timeout=60)

def main():
    only = None
    if '--only' in sys.argv:
        only = set(sys.argv[sys.argv.index('--only') + 1].split(','))
    entries = json.load(open(os.path.join(ROOT, 'app/assets/pack/entries.json'), encoding='utf-8'))['entries']
    files = {}
    for f in glob.glob(os.path.join(ROOT, 'content/entries/*.yaml')):
        for m in re.finditer(r'^- id: (\S+)$', open(f, encoding='utf-8').read(), re.M):
            files[m.group(1)] = f
    yml_path = os.path.join(ROOT, 'content/images/images.yaml')
    yml = open(yml_path, encoding='utf-8').read()
    made = []
    tmp = tempfile.mkdtemp()
    for e in entries:
        if e.get('imageIds') or (only and e['id'] not in only):
            continue
        body, box = svg_for(e)
        svg = f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">{body}</svg>'
        sp = os.path.join(ROOT, 'design/signs', f"{e['id']}.svg")
        open(sp, 'w', encoding='utf-8').write(svg)
        png = os.path.join(tmp, f"{e['id']}.png")
        rasterize(sp, png)
        out = os.path.join(ROOT, 'content/images', f"{e['id']}_drawn.webp")
        subprocess.run(['cwebp', '-quiet', '-q', '60', '-m', '6', '-metadata', 'none', '-resize', '720', '0', png, '-o', out], check=True)
        if f"id: img_{e['id']}_1\n" not in yml:
            box = {k: max(0.0, min(1.0, v)) for k, v in box.items()}
            yml = yml.rstrip('\n') + '\n' + '\n'.join([
                f"- id: img_{e['id']}_1", f"  file: {e['id']}_drawn.webp", '  source: drawn', '  license: own',
                '  author: "Ganpan"', '  attribution: "Drawn sign (Ganpan) · real photo coming soon"',
                '  keywordBox: { x: %.3f, y: %.3f, w: %.3f, h: %.3f }' % (box['x'], box['y'], box['w'], box['h'])]) + '\n'
        f = files[e['id']]
        t = open(f, encoding='utf-8').read()
        m = re.search(r'^- id: ' + re.escape(e['id']) + r'$', t, re.M)
        nxt = re.search(r'^- id: ', t[m.end():], re.M)
        end = m.end() + (nxt.start() if nxt else len(t) - m.end())
        block = t[m.start():end]
        nb = re.sub(r'^  images: \[\]$', f"  images: [img_{e['id']}_1]", block, count=1, flags=re.M)
        open(f, 'w', encoding='utf-8').write(t[:m.start()] + nb + t[end:])
        made.append(e['id'])
    open(yml_path, 'w', encoding='utf-8').write(yml)
    sizes = [os.path.getsize(os.path.join(ROOT, 'content/images', f'{i}_drawn.webp')) for i in made]
    print(f'그린 간판 {len(made)}장' + (f', 평균 {sum(sizes) / len(sizes) / 1024:.1f}KB' if sizes else ''))

main()
