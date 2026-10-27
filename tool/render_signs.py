"""간판 장면을 Claude가 직접 그린다(3D 렌더 느낌의 임시 이미지, PRD 9.2 v1.0.2).

swap_signs.py(실사진 글자 바꾸기)는 배경 사진 하나를 한 번만 쓰고, 나머지 항목은 이 도구로 그린다(사용자 결정 2026-10-27:
"건물 겹치게 만들지 말고 겹치는 만큼만 직접 만들어"). 장면은 항목 id로 정한 난수라 항목마다 다르고, 다시 돌려도 같다.

사용:
  python3 tool/render_signs.py --only id,id [--no-build]     # 고른 항목을 그려 drawn 기록으로
  python3 tool/render_signs.py --sample id,id <출력 폴더>      # 저장소는 건드리지 않고 미리보기만

장면(카테고리별):
  가게(food·services·medical): 1층 가게 정면 — 벽 재질(타일·벽돌·콘크리트·석재·도장), 간판(라이트박스·입체 글자·평판), 쇼윈도·문·차양·셔터,
                              위층 창·실외기·전선·화분·입간판(글자 없음), 양옆 가게(흐릿, 글자 없음), 보도블록
  교통(transit): 도로 안내판(녹색) · 지하철 안내판(천장 매달림) · 정류장 기둥 표지
  안내(info): 벽 명판(금속·아크릴) · 공원 안내판 · 유리문 시트 · 표지석
  이름난 곳(SPECIAL): 숭례문 — 뒤에 그 문이 보이는 갈색 관광지 안내판 · 입국심사·공항철도 — 공항 안 매달린 안내판(QA M8)
그다음 카메라처럼: 원근(비스듬히), 간판에서 먼 곳 흐림, 렌즈 부드러움, 색감, 비네팅, 센서 노이즈, JPEG → 720×540 WebP(q50).
글자는 키워드만(영어·로고·사람 얼굴 없음). Vision으로 키워드가 읽히는지 확인하고, 안 읽히면 다른 장면으로 다시(최대 4번).
"""
import argparse, hashlib, json, math, os, random, re, subprocess, sys, tempfile
import numpy as np, cv2

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'tool'))
CHROME = os.environ.get('CHROME') or next((p for p in [
    '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
    '/Users/Shared/Previously Relocated Items 1/Security/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
] if os.path.exists(p)), None)
W, H = 1280, 960
FONTS = ["'Apple SD Gothic Neo'", "'AppleGothic'", "'AppleMyungjo'"]
TMP = tempfile.mkdtemp()


def esc(s):
    return s.replace('&', '&amp;').replace('<', '&lt;').replace('>', '&gt;')


def tw(s, fs):
    return sum(fs * (0.98 if '가' <= c <= '힣' else 0.32 if c == ' ' else 0.62) for c in s)


def fit(s, maxw, start, lo=34):
    fs = start
    while fs > lo and tw(s, fs) > maxw:
        fs -= 2
    return fs


def hexc(rgb):
    return '#%02x%02x%02x' % tuple(int(max(0, min(255, v))) for v in rgb)


def shade(c, k):
    c = c.lstrip('#')
    return hexc([int(c[i:i + 2], 16) * k for i in (0, 2, 4)])


def mix(a, b, t):
    a, b = a.lstrip('#'), b.lstrip('#')
    return hexc([int(a[i:i + 2], 16) * (1 - t) + int(b[i:i + 2], 16) * t for i in (0, 2, 4)])


# ---- 공통 정의(질감 필터·그라데이션) ----
def defs(r):
    seed = r.randint(1, 999)
    az = r.choice([215, 235, 300, 320])
    return f'''<defs>
<filter id="rough" x="0" y="0" width="100%" height="100%" color-interpolation-filters="sRGB">
 <feTurbulence type="fractalNoise" baseFrequency="0.9" numOctaves="4" seed="{seed}" result="n"/>
 <feDiffuseLighting in="n" lighting-color="#fff" surfaceScale="1.4" result="l"><feDistantLight azimuth="{az}" elevation="58"/></feDiffuseLighting>
 <feComposite in="l" in2="SourceGraphic" operator="arithmetic" k1="1.05" k2="0" k3="0" k4="0"/></filter>
<filter id="fine" x="0" y="0" width="100%" height="100%" color-interpolation-filters="sRGB">
 <feTurbulence type="fractalNoise" baseFrequency="2.2" numOctaves="2" seed="{seed + 1}" result="n"/>
 <feDiffuseLighting in="n" lighting-color="#fff" surfaceScale="0.6" result="l"><feDistantLight azimuth="{az}" elevation="70"/></feDiffuseLighting>
 <feComposite in="l" in2="SourceGraphic" operator="arithmetic" k1="1.02" k2="0" k3="0" k4="0"/></filter>
<filter id="grime" x="0" y="0" width="100%" height="100%"><feTurbulence type="fractalNoise" baseFrequency="0.006 0.03" numOctaves="3" seed="{seed + 2}"/>
 <feColorMatrix values="0 0 0 0 0.22  0 0 0 0 0.2  0 0 0 0 0.18  0 0 0 -1.2 0.78"/></filter>
<filter id="b2"><feGaussianBlur stdDeviation="2"/></filter>
<filter id="b6"><feGaussianBlur stdDeviation="6"/></filter>
<filter id="b14"><feGaussianBlur stdDeviation="14"/></filter>
<filter id="glow"><feGaussianBlur stdDeviation="5" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
<linearGradient id="alu" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#e3e6e9"/><stop offset="0.45" stop-color="#a3a9ae"/><stop offset="0.55" stop-color="#8d9398"/><stop offset="1" stop-color="#cfd3d6"/></linearGradient>
<linearGradient id="hl" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff" stop-opacity="0.32"/><stop offset="0.5" stop-color="#fff" stop-opacity="0"/><stop offset="1" stop-color="#000" stop-opacity="0.12"/></linearGradient>
<linearGradient id="shadeDown" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#000" stop-opacity="0.5"/><stop offset="1" stop-color="#000" stop-opacity="0"/></linearGradient>
<linearGradient id="sun" x1="{r.choice([0, 1])}" y1="0" x2="{r.choice([0, 1])}" y2="1"><stop offset="0" stop-color="#fff6e0" stop-opacity="{r.uniform(0.05, 0.22):.2f}"/><stop offset="1" stop-color="#1a2230" stop-opacity="{r.uniform(0.05, 0.25):.2f}"/></linearGradient>
<linearGradient id="glass" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#6b8091"/><stop offset="0.42" stop-color="#2b3741"/><stop offset="0.5" stop-color="#9fb1bd"/><stop offset="0.58" stop-color="#34424d"/><stop offset="1" stop-color="#1f2830"/></linearGradient>
</defs>'''


def label(kw, x, y, fs, fill, font, weight=800, anchor='middle', extra=''):
    return (f'<text x="{x:.0f}" y="{y:.0f}" font-family="{font}" font-weight="{weight}" font-size="{fs}" fill="{fill}" '
            f'text-anchor="{anchor}" {extra}>{esc(kw)}</text>')


def kwbox(kw, cx, base, fs):
    w = tw(kw, fs)
    return (cx - w / 2 - fs * 0.1, base - fs * 0.92, w + fs * 0.2, fs * 1.18)


# ---- 벽 재질 ----
def wall(r, x, y, w, h):
    kind = r.choice(['tile', 'brick', 'concrete', 'stone', 'paint'])
    out = []
    if kind == 'tile':
        base = r.choice(['#d8d2c8', '#c9c4bd', '#e2ddd3', '#b9b4ad', '#d4cfc4', '#a9a49c'])
        tw_, th_ = r.choice([(120, 60), (90, 45), (160, 80), (60, 60)])
        out.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{base}" filter="url(#rough)"/>')
        g = mix(base, '#555555', 0.35)
        rows = []
        for j, yy in enumerate(range(int(y), int(y + h), th_)):
            off = (j % 2) * tw_ // 2 if r.random() < 0.6 else 0
            for xx in range(int(x) - off, int(x + w), tw_):
                if r.random() < 0.25:
                    rows.append(f'<rect x="{xx}" y="{yy}" width="{tw_}" height="{th_}" fill="{shade(base, r.uniform(0.92, 1.06))}" opacity="0.6"/>')
            rows.append(f'<line x1="{x}" y1="{yy}" x2="{x + w}" y2="{yy}" stroke="{g}" stroke-width="2"/>')
        out += rows
        for xx in range(int(x), int(x + w), tw_):
            out.append(f'<line x1="{xx}" y1="{y}" x2="{xx}" y2="{y + h}" stroke="{g}" stroke-width="2" opacity="0.7"/>')
    elif kind == 'brick':
        base = r.choice(['#8b4a3a', '#9a5a45', '#7a3f33', '#a86b52', '#6d4a3f'])
        out.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{mix(base, "#cccccc", 0.4)}"/>')
        bw, bh = 66, 22
        for j, yy in enumerate(range(int(y), int(y + h), bh + 4)):
            off = (j % 2) * (bw // 2)
            for xx in range(int(x) - off, int(x + w), bw + 4):
                out.append(f'<rect x="{xx}" y="{yy}" width="{bw}" height="{bh}" fill="{shade(base, r.uniform(0.82, 1.15))}"/>')
        out.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="#fff" opacity="0.001" filter="url(#fine)"/>')
    elif kind == 'stone':
        base = r.choice(['#9c968e', '#b5aea4', '#6f6c69', '#8a8580', '#c2bcb2'])
        out.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{base}" filter="url(#rough)"/>')
        sw, sh = r.choice([(240, 120), (300, 150), (200, 200)])
        for yy in range(int(y), int(y + h), sh):
            out.append(f'<line x1="{x}" y1="{yy}" x2="{x + w}" y2="{yy}" stroke="{shade(base, 0.7)}" stroke-width="3"/>')
            for xx in range(int(x), int(x + w), sw):
                out.append(f'<rect x="{xx}" y="{yy}" width="{sw}" height="{sh}" fill="{shade(base, r.uniform(0.9, 1.08))}" opacity="0.5"/>')
                out.append(f'<line x1="{xx}" y1="{yy}" x2="{xx}" y2="{yy + sh}" stroke="{shade(base, 0.7)}" stroke-width="3"/>')
    else:
        base = r.choice(['#d9d4cb', '#c7cdd1', '#e6e1d6', '#bfc4bf', '#d6c9b5', '#a5adb3'])
        out.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{base}" filter="url(#{"rough" if kind == "concrete" else "fine"})"/>')
    out.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" filter="url(#grime)" opacity="{r.uniform(0.25, 0.6):.2f}"/>')
    return ''.join(out)


def windows_row(r, x0, x1, y, h):
    n = r.randint(2, 4)
    gap = (x1 - x0) / n
    out = []
    for i in range(n):
        wx = x0 + gap * i + gap * 0.15
        ww = gap * 0.7
        out.append(f'<rect x="{wx:.0f}" y="{y - 8}" width="{ww + 16:.0f}" height="{h + 16}" fill="{r.choice(["#e9e9e7", "#4b4f53", "#c8c6c0"])}"/>')
        out.append(f'<rect x="{wx + 8:.0f}" y="{y}" width="{ww:.0f}" height="{h}" fill="url(#glass)"/>')
        out.append(f'<rect x="{wx + 8 + ww / 2 - 3:.0f}" y="{y}" width="6" height="{h}" fill="#ddd"/>')
        if r.random() < 0.4:
            out.append(f'<rect x="{wx + 14:.0f}" y="{y + 8}" width="{ww * 0.42:.0f}" height="{h - 16}" fill="{r.choice(["#efe9dc", "#d9e3ea", "#f3efe6"])}" opacity="0.85"/>')
        out.append(f'<path d="M{wx + 8:.0f} {y + h} l{ww * 0.35:.0f} {-h} h{ww * 0.12:.0f} l{-ww * 0.35:.0f} {h}z" fill="#fff" opacity="0.12"/>')
        if r.random() < 0.3:  # 실외기
            ax = wx + ww * 0.2
            out.append(f'<rect x="{ax:.0f}" y="{y + h + 14}" width="110" height="78" fill="#e8e8e4" stroke="#aaa"/>'
                       f'<circle cx="{ax + 55:.0f}" cy="{y + h + 53}" r="28" fill="#cfcfcb" stroke="#999" stroke-width="3"/>')
    return ''.join(out)


def wires(r):
    out = []
    for _ in range(r.randint(0, 3)):
        y0, y1, sag = r.randint(-20, 160), r.randint(-20, 160), r.randint(30, 110)
        out.append(f'<path d="M-20 {y0} Q{W / 2 + r.randint(-200, 200)} {max(y0, y1) + sag} {W + 20} {y1}" stroke="#191919" '
                   f'stroke-width="{r.choice([3, 4, 6])}" fill="none" opacity="0.85"/>')
    return ''.join(out)


def sky(r, y0=0, y1=H):
    top, bot = r.choice([('#7fa9d6', '#d8e6f2'), ('#a9bccd', '#e9eef2'), ('#9cc3e8', '#eaf2f8'), ('#b8c2cc', '#dfe3e6')])
    return (f'<linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{top}"/><stop offset="1" stop-color="{bot}"/></linearGradient>'
            f'<rect x="0" y="{y0}" width="{W}" height="{y1 - y0}" fill="url(#sky)"/>')


def trees(r, y, n=8, blur=14):
    out = []
    for _ in range(n):
        cx, rr = r.randint(-50, W + 50), r.randint(70, 170)
        g = r.choice(['#4c6b3c', '#5d7d45', '#3d5a35', '#6e8a52', '#7f9b5c'])
        out.append(f'<ellipse cx="{cx}" cy="{y + r.randint(-40, 60)}" rx="{rr}" ry="{rr * r.uniform(0.7, 1.1):.0f}" fill="{g}"/>')
    return f'<g filter="url(#b{blur})">' + ''.join(out) + '</g>'


# ---- 가게 장면 ----
SIGN_COLORS = [('#c0392b', '#fff'), ('#1f5fa8', '#fff'), ('#1e7d4b', '#fff'), ('#f2c230', '#2a2a2a'), ('#ffffff', '#c0392b'),
               ('#ffffff', '#1f4f8a'), ('#2b2b2b', '#f5d76e'), ('#6a2c91', '#fff'), ('#e67e22', '#fff'), ('#0f6b6b', '#fff'),
               ('#f4efe6', '#2a2a2a'), ('#8e1b1b', '#fde8b0'), ('#13294b', '#ffffff'), ('#f7f7f2', '#1e7d4b'), ('#d35400', '#ffffff')]


def store(r, kw):
    font = r.choice(FONTS[:2] * 3 + FONTS[2:])
    style = r.choice(['lightbox', 'lightbox', 'channel', 'panel'])
    board, ink = r.choice(SIGN_COLORS)
    sx0, sx1 = r.randint(60, 200), W - r.randint(60, 200)
    sy0 = r.randint(250, 330)
    sh = r.randint(190, 250)
    g = [defs(r), wall(r, 0, 0, W, H)]
    g.append(windows_row(r, sx0, sx1, r.randint(30, 60), sy0 - r.randint(130, 170)))
    g.append(wires(r))
    # 양옆 가게(흐릿한 색 간판, 글자 없음)
    for side in (0, 1):
        if r.random() < 0.8:
            c = r.choice(SIGN_COLORS)[0]
            xx = -60 if side == 0 else sx1 + 40
            g.append(f'<rect x="{xx}" y="{sy0 + r.randint(-20, 30)}" width="{max(60, sx0 - 10) if side == 0 else W - sx1}" height="{sh * 0.8:.0f}" fill="{c}" filter="url(#b6)"/>')
    # 간판
    fs = fit(kw, (sx1 - sx0) * 0.78, int(sh * 0.62))
    cx, base = (sx0 + sx1) / 2 + r.randint(-30, 30), sy0 + sh / 2 + fs * 0.36
    if style == 'lightbox':
        g.append(f'<rect x="{sx0 + 10}" y="{sy0 + 22}" width="{sx1 - sx0}" height="{sh}" fill="#000" opacity="0.35" filter="url(#b14)"/>')
        g.append(f'<rect x="{sx0 - 14}" y="{sy0 - 14}" width="{sx1 - sx0 + 28}" height="{sh + 28}" rx="4" fill="url(#alu)"/>')
        g.append(f'<rect x="{sx0}" y="{sy0}" width="{sx1 - sx0}" height="{sh}" fill="{board}"/>')
        g.append(f'<rect x="{sx0}" y="{sy0}" width="{sx1 - sx0}" height="{sh}" fill="url(#hl)"/>')
        if r.random() < 0.5:  # 띠
            g.append(f'<rect x="{sx0}" y="{sy0 + sh - 26}" width="{sx1 - sx0}" height="14" fill="{ink}" opacity="0.8"/>')
        g.append(label(kw, cx + 5, base + 6, fs, '#000', font, extra='opacity="0.25" filter="url(#b2)"'))
        g.append(label(kw, cx, base, fs, ink, font, extra='filter="url(#glow)"' if r.random() < 0.5 else ''))
        g.append(f'<rect x="{sx0}" y="{sy0}" width="{sx1 - sx0}" height="{sh}" filter="url(#grime)" opacity="0.18"/>')
    elif style == 'channel':
        panel = r.choice(['#2e2e30', '#e8e6e1', '#5a4636', '#1d2b3a', None])
        if panel:
            g.append(f'<rect x="{sx0}" y="{sy0}" width="{sx1 - sx0}" height="{sh}" fill="{panel}" filter="url(#fine)"/>')
            ink = r.choice(['#f2d27a', '#ffffff', '#e74c3c', '#f5f5f5']) if panel in ('#2e2e30', '#1d2b3a', '#5a4636') else r.choice(['#1f4f8a', '#c0392b', '#2a2a2a', '#1e7d4b'])
        else:
            ink = r.choice(['#1f4f8a', '#c0392b', '#2a2a2a', '#f2d27a'])
        g.append(label(kw, cx + 10, base + 14, fs, '#000', font, extra='opacity="0.35" filter="url(#b6)"'))
        for d in range(7, 0, -1):  # 입체 글자 두께
            g.append(label(kw, cx + d * 0.8, base + d * 0.8, fs, shade(ink, 0.55), font))
        g.append(label(kw, cx, base, fs, ink, font))
        g.append(label(kw, cx, base, fs, 'url(#hl)', font))
    else:
        g.append(f'<rect x="{sx0}" y="{sy0}" width="{sx1 - sx0}" height="{sh}" fill="{board}" stroke="{shade(board, 0.7)}" stroke-width="8"/>')
        g.append(f'<rect x="{sx0}" y="{sy0}" width="{sx1 - sx0}" height="{sh}" fill="url(#hl)"/>')
        g.append(label(kw, cx, base, fs, ink, font))
        g.append(f'<rect x="{sx0}" y="{sy0}" width="{sx1 - sx0}" height="{sh}" filter="url(#grime)" opacity="0.3"/>')
        for xx in (sx0 + 16, sx1 - 16):
            for yy in (sy0 + 16, sy0 + sh - 16):
                g.append(f'<circle cx="{xx}" cy="{yy}" r="5" fill="#999"/>')
    box = kwbox(kw, cx, base, fs)
    # 1층: 쇼윈도·문·셔터·차양
    fy = sy0 + sh + r.randint(30, 60)
    g.append(f'<rect x="{sx0 - 30}" y="{fy}" width="{sx1 - sx0 + 60}" height="{H - fy}" fill="{r.choice(["#3a3f44", "#2b2b2b", "#8a8f94", "#d9d9d6"])}"/>')
    if r.random() < 0.45:
        ac = r.choice(SIGN_COLORS)[0]
        stripes = r.random() < 0.5
        g.append(f'<path d="M{sx0 - 30} {fy} h{sx1 - sx0 + 60} l40 70 h{-(sx1 - sx0 + 140)}z" fill="{ac}"/>')
        if stripes:
            for k in range(0, sx1 - sx0 + 60, 70):
                g.append(f'<path d="M{sx0 - 30 + k} {fy} h35 l{8 + k * 0.06:.0f} 70 h-35z" fill="#fff" opacity="0.85"/>')
        g.append(f'<rect x="{sx0 - 70}" y="{fy + 70}" width="{sx1 - sx0 + 140}" height="50" fill="url(#shadeDown)"/>')
        fy2 = fy + 70
    else:
        g.append(f'<rect x="{sx0 - 30}" y="{fy}" width="{sx1 - sx0 + 60}" height="40" fill="url(#shadeDown)"/>')
        fy2 = fy
    gx0, gx1 = sx0 - 10, sx1 + 10
    door_w = r.randint(170, 230)
    door_x = r.choice([gx0 + 20, gx1 - door_w - 20, (gx0 + gx1) / 2 - door_w / 2])
    if r.random() < 0.15:  # 셔터 반쯤
        g.append(f'<rect x="{gx0}" y="{fy2 + 20}" width="{gx1 - gx0}" height="{(H - fy2) * 0.45:.0f}" fill="#b9bcbf"/>')
        for yy in range(int(fy2 + 20), int(fy2 + 20 + (H - fy2) * 0.45), 12):
            g.append(f'<line x1="{gx0}" y1="{yy}" x2="{gx1}" y2="{yy}" stroke="#8e9194" stroke-width="2"/>')
        fy2 += (H - fy2) * 0.45
    g.append(f'<rect x="{gx0}" y="{fy2 + 20}" width="{gx1 - gx0}" height="{H - fy2}" fill="url(#glass)"/>')
    blobs = ''.join(f'<rect x="{r.randint(gx0, gx1 - 120)}" y="{r.randint(int(fy2) + 60, H - 60)}" width="{r.randint(60, 220)}" height="{r.randint(30, 160)}" '
                    f'fill="{r.choice(["#e8dcc4", "#f4f4f2", "#c77d5a", "#7a8b5c", "#d9a441", "#fbe9d0", "#9b3d32"])}"/>' for _ in range(r.randint(5, 10)))
    g.append(f'<g filter="url(#b14)" opacity="0.65">{blobs}</g>')
    if r.random() < 0.6:
        g.append(f'<g opacity="0.55">' + ''.join(f'<rect x="{gx0}" y="{yy}" width="{gx1 - gx0}" height="6" fill="#ddd"/>' for yy in range(int(fy2) + 120, H, r.randint(70, 110))) + '</g>')
    g.append(f'<path d="M{gx0} {fy2 + 20} L{gx0 + 260} {fy2 + 20} L{gx0 + 90} {H} L{gx0} {H}Z" fill="#fff" opacity="0.10"/>')
    g.append(f'<rect x="{door_x:.0f}" y="{fy2 + 20}" width="{door_w}" height="{H - fy2}" fill="none" stroke="url(#alu)" stroke-width="12"/>')
    g.append(f'<rect x="{door_x + door_w - 34:.0f}" y="{fy2 + 140}" width="12" height="110" rx="5" fill="#d6d6d6"/>')
    for xx in range(int(gx0), int(gx1), r.randint(160, 260)):
        g.append(f'<rect x="{xx}" y="{fy2 + 20}" width="10" height="{H - fy2}" fill="url(#alu)"/>')
    # 보도·소품
    g.append(f'<rect x="0" y="{H - 50}" width="{W}" height="50" fill="{r.choice(["#9c958c", "#8a8d90", "#b3a99b"])}" filter="url(#rough)"/>')
    for xx in range(0, W, 80):
        g.append(f'<line x1="{xx}" y1="{H - 50}" x2="{xx - 20}" y2="{H}" stroke="#6f6a64" stroke-width="2"/>')
    if r.random() < 0.6:
        px = r.choice([r.randint(20, 160), r.randint(W - 260, W - 120)])
        g.append(f'<rect x="{px}" y="{H - 150}" width="110" height="110" fill="{r.choice(["#6d4c3d", "#555", "#a0522d"])}"/>'
                 f'<g filter="url(#b2)">' + ''.join(f'<ellipse cx="{px + 55 + r.randint(-60, 60)}" cy="{H - 170 - r.randint(0, 90)}" rx="{r.randint(25, 50)}" ry="{r.randint(30, 60)}" fill="{r.choice(["#3f6b35", "#527d3e", "#2f5530"])}"/>' for _ in range(7)) + '</g>')
    if r.random() < 0.4:  # 입간판(글자 없음, 그림만)
        bx = r.choice([r.randint(200, 400), r.randint(W - 520, W - 300)])
        c = r.choice(SIGN_COLORS)[0]
        g.append(f'<path d="M{bx} {H - 30} L{bx + 30} {H - 260} L{bx + 150} {H - 260} L{bx + 180} {H - 30}Z" fill="{c}" stroke="#444" stroke-width="4"/>'
                 f'<circle cx="{bx + 90}" cy="{H - 160}" r="40" fill="#fff" opacity="0.85"/>')
    g.append(f'<rect width="{W}" height="{H}" fill="url(#sun)"/>')
    return ''.join(g), box


# ---- 교통 장면 ----
def arrow(x, y, s, d, color, sw=None):
    sw = sw or s * 0.18
    dx = {'l': -1, 'r': 1}.get(d, 0)
    if d in ('l', 'r'):
        return (f'<path d="M{x - dx * s} {y} H{x + dx * s * 0.6} M{x + dx * s * 0.2} {y - s * 0.45} L{x + dx * s} {y} L{x + dx * s * 0.2} {y + s * 0.45}" '
                f'stroke="{color}" stroke-width="{sw:.0f}" fill="none" stroke-linejoin="miter"/>')
    return (f'<path d="M{x} {y + s} V{y - s * 0.6} M{x - s * 0.45} {y - s * 0.2} L{x} {y - s} L{x + s * 0.45} {y - s * 0.2}" '
            f'stroke="{color}" stroke-width="{sw:.0f}" fill="none"/>')


def transit(r, kw):
    font = r.choice(FONTS[:2])
    kind = r.choice(['road', 'road', 'subway', 'subway', 'pole'])
    g = [defs(r)]
    if kind == 'road':
        g.append(sky(r))
        g.append(trees(r, H - r.randint(120, 260), r.randint(5, 10)))
        if r.random() < 0.5:
            g.append(f'<g filter="url(#b6)">' + ''.join(f'<rect x="{r.randint(0, W)}" y="{r.randint(500, 750)}" width="{r.randint(80, 220)}" height="{H}" fill="{r.choice(["#c9c5bd", "#9ea4aa", "#d8d2c4"])}"/>' for _ in range(5)) + '</g>')
        g.append(wires(r))
        green = r.choice(['#0b7a4b', '#0f7d55', '#08704a', '#1d4f91'])
        x0, x1 = r.randint(120, 260), W - r.randint(120, 260)
        y0, y1 = r.randint(150, 230), r.randint(560, 680)
        px = r.choice([x0 + 80, x1 - 80])
        g.append(f'<rect x="{px - 18}" y="{y1}" width="36" height="{H}" fill="url(#alu)"/>')
        g.append(f'<rect x="{x0 + 12}" y="{y0 + 16}" width="{x1 - x0}" height="{y1 - y0}" fill="#000" opacity="0.3" filter="url(#b6)"/>')
        g.append(f'<rect x="{x0}" y="{y0}" width="{x1 - x0}" height="{y1 - y0}" rx="16" fill="{green}"/>')
        g.append(f'<rect x="{x0 + 14}" y="{y0 + 14}" width="{x1 - x0 - 28}" height="{y1 - y0 - 28}" rx="10" fill="none" stroke="#f2f2f2" stroke-width="6"/>')
        fs = fit(kw, (x1 - x0) * 0.8, 170)
        cx, base = (x0 + x1) / 2, y0 + (y1 - y0) * 0.42 + fs * 0.36
        g.append(label(kw, cx, base, fs, '#f4f4f4', font, 700))
        d = r.choice(['l', 'r', 'u'])
        g.append(arrow(cx + (0 if d != 'u' else 0), y0 + (y1 - y0) * 0.78, 110, d, '#f4f4f4', 26))
        if r.random() < 0.5:
            nx = r.choice([x0 + 70, x1 - 70])
            g.append(f'<rect x="{nx - 40}" y="{y0 + 40}" width="80" height="56" rx="8" fill="#1f4fa0" stroke="#fff" stroke-width="4"/>'
                     f'<text x="{nx}" y="{y0 + 82}" font-family="Arial" font-weight="700" font-size="38" fill="#fff" text-anchor="middle">{r.randint(1, 99)}</text>')
        g.append(f'<rect x="{x0}" y="{y0}" width="{x1 - x0}" height="{y1 - y0}" filter="url(#grime)" opacity="0.2"/>')
    elif kind == 'subway':
        ceil = r.choice(['#d9d9d6', '#bfc3c6', '#e8e6e0'])
        g.append(f'<rect width="{W}" height="{H}" fill="{ceil}"/>')
        for xx in range(-200, W + 200, 160):
            g.append(f'<line x1="{xx}" y1="0" x2="{xx + 120}" y2="260" stroke="#999" stroke-width="2"/>')
        g.append(f'<rect x="0" y="0" width="{W}" height="260" fill="#fff" opacity="0.25"/>')
        for xx in range(60, W, 300):
            g.append(f'<rect x="{xx}" y="40" width="200" height="22" rx="6" fill="#fffdf2" filter="url(#glow)"/>')
        g.append(wall(random.Random(r.random()), 0, 300, W, H - 300).replace('filter="url(#grime)"', 'filter="url(#grime)" opacity="0.1"'))
        g.append(f'<g filter="url(#b6)">' + ''.join(f'<rect x="{r.randint(0, W)}" y="{r.randint(600, 760)}" width="{r.randint(40, 90)}" height="{r.randint(150, 260)}" rx="30" fill="{r.choice(["#333", "#556", "#7a6a5a", "#2d3b4a"])}"/>' for _ in range(r.randint(2, 6))) + '</g>')
        panel, ink = r.choice([('#1f2a44', '#ffffff'), ('#2b2b2b', '#ffd34d'), ('#f4f4f2', '#1f2a44'), ('#0f4c81', '#ffffff')])
        x0, x1 = r.randint(80, 200), W - r.randint(80, 200)
        y0, y1 = r.randint(230, 290), r.randint(470, 540)
        for xx in (x0 + 60, x1 - 60):
            g.append(f'<rect x="{xx - 5}" y="0" width="10" height="{y0}" fill="#777"/>')
        g.append(f'<rect x="{x0 + 10}" y="{y0 + 20}" width="{x1 - x0}" height="{y1 - y0}" fill="#000" opacity="0.3" filter="url(#b14)"/>')
        g.append(f'<rect x="{x0}" y="{y0}" width="{x1 - x0}" height="{y1 - y0}" rx="6" fill="{panel}"/>')
        g.append(f'<rect x="{x0}" y="{y0}" width="{x1 - x0}" height="{y1 - y0}" rx="6" fill="url(#hl)"/>')
        line = r.choice(['#0052a4', '#00a84d', '#ef7c1c', '#00a5de', '#996cac', '#cd7c2f', '#747f00', '#e6186c', '#bdb092'])
        g.append(f'<circle cx="{x0 + 90}" cy="{(y0 + y1) / 2:.0f}" r="48" fill="{line}"/>'
                 f'<text x="{x0 + 90}" y="{(y0 + y1) / 2 + 22:.0f}" font-family="Arial" font-weight="700" font-size="62" fill="#fff" text-anchor="middle">{r.randint(1, 9)}</text>')
        fs = fit(kw, (x1 - x0) * 0.6, int((y1 - y0) * 0.55))
        cx, base = (x0 + x1) / 2 + 30, (y0 + y1) / 2 + fs * 0.36
        g.append(label(kw, cx, base, fs, ink, font, 700))
        g.append(arrow(x1 - 100, (y0 + y1) / 2, 50, r.choice(['l', 'r', 'u']), ink, 14))
    else:
        g.append(sky(r, 0, H * 0.6))
        g.append(f'<rect x="0" y="{H * 0.55:.0f}" width="{W}" height="{H * 0.45:.0f}" fill="{r.choice(["#8d8f91", "#a29d96"])}" filter="url(#rough)"/>')
        g.append(trees(r, H * 0.5, r.randint(4, 9)))
        g.append(f'<g filter="url(#b6)">' + ''.join(f'<rect x="{r.randint(0, W)}" y="{r.randint(300, 500)}" width="{r.randint(120, 300)}" height="{r.randint(200, 400)}" fill="{r.choice(["#d0c9bc", "#a7aeb5", "#e2ddd2"])}"/>' for _ in range(4)) + '</g>')
        px = r.randint(500, 760)
        g.append(f'<rect x="{px - 14}" y="200" width="28" height="{H}" fill="url(#alu)"/>')
        panel, ink = r.choice([('#1d5fb4', '#ffffff'), ('#ffffff', '#1d5fb4'), ('#0b7a4b', '#ffffff'), ('#f2c230', '#222')])
        x0, x1, y0, y1 = px - 280, px + 280, 150, 470
        g.append(f'<rect x="{x0 + 8}" y="{y0 + 14}" width="560" height="320" rx="30" fill="#000" opacity="0.3" filter="url(#b6)"/>')
        g.append(f'<rect x="{x0}" y="{y0}" width="560" height="320" rx="30" fill="{panel}" stroke="#ddd" stroke-width="6"/>')
        g.append(f'<rect x="{x0}" y="{y0}" width="560" height="320" rx="30" fill="url(#hl)"/>')
        g.append(f'<rect x="{px - 50}" y="{y0 + 30}" width="100" height="70" rx="12" fill="{ink}" opacity="0.9"/>'
                 f'<rect x="{px - 34}" y="{y0 + 44}" width="68" height="30" rx="4" fill="{panel}"/>')
        fs = fit(kw, 470, 120)
        cx, base = px, y0 + 210 + fs * 0.36
        g.append(label(kw, cx, base, fs, ink, font, 700))
    box = kwbox(kw, cx, base, fs)
    g.append(f'<rect width="{W}" height="{H}" fill="url(#sun)"/>')
    return ''.join(g), box


# ---- 안내 장면 ----
def info(r, kw):
    font = r.choice(FONTS[:2] * 2 + FONTS[2:])
    kind = r.choice(['plaque', 'plaque', 'board', 'glass', 'stone'])
    g = [defs(r)]
    if kind == 'plaque':
        g.append(wall(r, 0, 0, W, H))
        plate, ink, accent = r.choice([('#f4f4f2', '#1f2a44', '#c0392b'), ('#1f2a44', '#ffffff', '#f2c230'), ('#d8d8d4', '#222', '#1d5fb4'),
                                       ('#fdfdf8', '#c0392b', '#c0392b'), ('#0b5e3c', '#ffffff', '#ffffff'), ('#c9a96a', '#2b1d0e', '#2b1d0e')])
        pw, ph = r.randint(700, 900), r.randint(380, 470)
        x0, y0 = (W - pw) / 2 + r.randint(-60, 60), (H - ph) / 2 + r.randint(-60, 40)
        g.append(f'<rect x="{x0 + 10}" y="{y0 + 14}" width="{pw}" height="{ph}" fill="#000" opacity="0.4" filter="url(#b6)"/>')
        g.append(f'<rect x="{x0}" y="{y0}" width="{pw}" height="{ph}" rx="{r.choice([4, 14, 24])}" fill="{plate}"/>')
        g.append(f'<rect x="{x0}" y="{y0}" width="{pw}" height="{ph}" rx="14" fill="url(#hl)"/>')
        if r.random() < 0.6:
            g.append(f'<rect x="{x0 + 30}" y="{y0 + 30}" width="{pw - 60}" height="{ph - 60}" rx="10" fill="none" stroke="{accent}" stroke-width="6"/>')
        if r.random() < 0.5:  # 그림 기호(글자 없음)
            ix, iy = x0 + pw / 2, y0 + 110
            g.append(f'<circle cx="{ix}" cy="{iy}" r="52" fill="none" stroke="{accent}" stroke-width="10"/>'
                     + (f'<line x1="{ix - 36}" y1="{iy - 36}" x2="{ix + 36}" y2="{iy + 36}" stroke="{accent}" stroke-width="10"/>' if r.random() < 0.5 and ('금' in kw or '없' in kw) else
                        arrow(ix, iy, 30, r.choice(['l', 'r', 'u']), accent, 10)))
            fs = fit(kw, pw * 0.8, 120)
            cx, base = x0 + pw / 2, y0 + ph * 0.66 + fs * 0.36
        else:
            fs = fit(kw, pw * 0.8, 150)
            cx, base = x0 + pw / 2, y0 + ph / 2 + fs * 0.36
        g.append(label(kw, cx, base, fs, ink, font))
        for xx in (x0 + 22, x0 + pw - 22):
            for yy in (y0 + 22, y0 + ph - 22):
                g.append(f'<circle cx="{xx:.0f}" cy="{yy:.0f}" r="7" fill="#9a9a9a" stroke="#666"/>')
        g.append(f'<rect x="{x0}" y="{y0}" width="{pw}" height="{ph}" filter="url(#grime)" opacity="0.25"/>')
    elif kind == 'board':
        g.append(sky(r, 0, H * 0.5))
        g.append(trees(r, H * 0.42, r.randint(6, 11)))
        g.append(f'<rect x="0" y="{H * 0.6:.0f}" width="{W}" height="{H * 0.4:.0f}" fill="{r.choice(["#7b9a52", "#a39073", "#8d8f91"])}" filter="url(#rough)"/>')
        g.append(trees(r, H * 0.72, 5, 6))
        wood = r.random() < 0.5
        x0, x1, y0, y1 = r.randint(180, 280), W - r.randint(180, 280), r.randint(170, 240), r.randint(560, 640)
        for xx in (x0 + 60, x1 - 60):
            g.append(f'<rect x="{xx - 18}" y="{y1 - 20}" width="36" height="{H}" fill="{"#6b4a2f" if wood else "url(#alu)"}"/>')
        g.append(f'<rect x="{x0 + 10}" y="{y0 + 16}" width="{x1 - x0}" height="{y1 - y0}" fill="#000" opacity="0.3" filter="url(#b6)"/>')
        if wood:
            g.append(f'<rect x="{x0}" y="{y0}" width="{x1 - x0}" height="{y1 - y0}" fill="#8a5a36" filter="url(#rough)"/>')
            for yy in range(y0, y1, 46):
                g.append(f'<line x1="{x0}" y1="{yy}" x2="{x1}" y2="{yy}" stroke="#5e3b22" stroke-width="3"/>')
            ink = r.choice(['#f6edd9', '#ffffff', '#2b1d0e'])
            fill_ = None
        else:
            fill_, ink = r.choice([('#2d5e3e', '#ffffff'), ('#f4f1e8', '#2d5e3e'), ('#5b4636', '#f6edd9'), ('#1f2a44', '#ffffff')])
            g.append(f'<rect x="{x0}" y="{y0}" width="{x1 - x0}" height="{y1 - y0}" rx="10" fill="{fill_}" stroke="#444" stroke-width="10"/>')
            g.append(f'<rect x="{x0}" y="{y0}" width="{x1 - x0}" height="{y1 - y0}" rx="10" fill="url(#hl)"/>')
        fs = fit(kw, (x1 - x0) * 0.8, 160)
        cx, base = (x0 + x1) / 2, (y0 + y1) / 2 + fs * 0.36
        g.append(label(kw, cx, base, fs, ink, font))
    elif kind == 'glass':
        g.append(wall(r, 0, 0, W, H))
        x0, x1 = 160, W - 160
        g.append(f'<rect x="{x0}" y="60" width="{x1 - x0}" height="{H}" fill="url(#glass)"/>')
        blobs = ''.join(f'<rect x="{r.randint(x0, x1 - 120)}" y="{r.randint(100, H - 100)}" width="{r.randint(80, 260)}" height="{r.randint(40, 200)}" '
                        f'fill="{r.choice(["#e8dcc4", "#f4f4f2", "#c77d5a", "#7a8b5c", "#d9a441", "#9b3d32"])}"/>' for _ in range(9))
        g.append(f'<g filter="url(#b14)" opacity="0.6">{blobs}</g>')
        g.append(f'<rect x="{x0}" y="60" width="{x1 - x0}" height="{H}" fill="none" stroke="url(#alu)" stroke-width="22"/>')
        g.append(f'<rect x="{(x0 + x1) / 2 - 6}" y="60" width="12" height="{H}" fill="url(#alu)"/>')
        band = r.choice(['#ffffff', '#c0392b', '#1d5fb4', '#f2c230'])
        y0 = r.randint(300, 420)
        g.append(f'<rect x="{x0 + 40}" y="{y0}" width="{x1 - x0 - 80}" height="200" rx="12" fill="{band}" opacity="0.92"/>')
        ink = '#222' if band in ('#ffffff', '#f2c230') else '#ffffff'
        fs = fit(kw, (x1 - x0 - 80) * 0.8, 130)
        cx, base = (x0 + x1) / 2, y0 + 100 + fs * 0.36
        g.append(label(kw, cx, base, fs, ink, font))
        g.append(f'<path d="M{x0} 60 L{x0 + 300} 60 L{x0 + 80} {H} L{x0} {H}Z" fill="#fff" opacity="0.12"/>')
        g.append(f'<rect x="{x1 - 140}" y="{y0 + 260}" width="16" height="140" rx="6" fill="#d6d6d6"/>')
    else:
        g.append(sky(r, 0, H * 0.45))
        g.append(trees(r, H * 0.4, r.randint(6, 10)))
        g.append(f'<rect x="0" y="{H * 0.62:.0f}" width="{W}" height="{H * 0.38:.0f}" fill="{r.choice(["#7b9a52", "#8f8a7c"])}" filter="url(#rough)"/>')
        stone = r.choice(['#b9b6ae', '#a19d95', '#cfccc4', '#8f8b84'])
        cx0, cy0 = W / 2 + r.randint(-80, 80), H * 0.55
        rx_, ry_ = r.randint(380, 470), r.randint(220, 270)
        pts = ' '.join(f'{cx0 + math.cos(a) * rx_ * r.uniform(0.9, 1.05):.0f},{cy0 + math.sin(a) * ry_ * r.uniform(0.85, 1.05):.0f}'
                       for a in [i * 2 * math.pi / 14 for i in range(14)])
        g.append(f'<ellipse cx="{cx0 + 20}" cy="{cy0 + ry_ - 10}" rx="{rx_}" ry="40" fill="#000" opacity="0.35" filter="url(#b14)"/>')
        g.append(f'<polygon points="{pts}" fill="{stone}" filter="url(#rough)" stroke="{shade(stone, 0.75)}" stroke-width="4" stroke-linejoin="round"/>')
        fs = fit(kw, rx_ * 1.4, 140)
        cx, base = cx0, cy0 + fs * 0.36
        ink = r.choice(['#2b2b2b', '#3a2a1a', '#7a1f1f', '#1f2a44'])
        g.append(label(kw, cx + 2, base + 3, fs, '#ffffff', font, extra='opacity="0.35"'))
        g.append(label(kw, cx, base, fs, ink, font))
        g.append(trees(r, H * 0.95, 6, 6))
    box = kwbox(kw, cx, base, fs)
    g.append(f'<rect width="{W}" height="{H}" fill="url(#sun)"/>')
    return ''.join(g), box


# ---- 이름난 곳(그 장소가 뒤에 보이는 관광 안내판) ----
def gate(r, kw):
    """숭례문: 도심 빌딩 앞 석축(홍예문) 위 2층 문루, 앞에 갈색 관광지 안내판."""
    font = r.choice(FONTS[:2])
    g = [defs(r), sky(r, 0, H * 0.75)]
    blds = ''.join(f'<rect x="{x}" y="{r.randint(60, 260)}" width="{r.randint(110, 200)}" height="{H}" fill="{r.choice(["#9aa3ab", "#b4bac0", "#7f8a94", "#c3c7ca"])}"/>'
                   for x in range(-40, W, 150))
    g.append(f'<g filter="url(#b6)" opacity="0.85">{blds}</g>')
    g.append(trees(r, H * 0.62, 9, 14))
    gx = W * 0.6 + r.randint(-30, 30)
    t = []
    # 석축과 홍예(무지개 문)
    t.append(f'<path d="M{gx - 400} 720 L{gx - 370} 450 L{gx + 370} 450 L{gx + 400} 720 Z" fill="#b8b2a6" filter="url(#rough)"/>')
    for yy in range(470, 720, 36):
        off = 0 if (yy // 36) % 2 else 40
        t.append(f'<line x1="{gx - 395}" y1="{yy}" x2="{gx + 395}" y2="{yy}" stroke="#8c867b" stroke-width="2"/>')
        for xx in range(int(gx - 400 + off), int(gx + 400), 80):
            t.append(f'<line x1="{xx}" y1="{yy}" x2="{xx}" y2="{yy + 36}" stroke="#8c867b" stroke-width="2"/>')
    t.append(f'<path d="M{gx - 70} 720 L{gx - 70} 600 A70 70 0 0 1 {gx + 70} 600 L{gx + 70} 720 Z" fill="#2a2622" stroke="#9c958a" stroke-width="10"/>')
    # 1층 문루
    t.append(f'<rect x="{gx - 330}" y="380" width="660" height="70" fill="#7e2b20"/>')
    for xx in range(int(gx - 320), int(gx + 330), 82):
        t.append(f'<rect x="{xx}" y="380" width="14" height="70" fill="#5c1d15"/>')
    t.append(f'<rect x="{gx - 340}" y="360" width="680" height="22" fill="#2f7d6d"/><rect x="{gx - 340}" y="372" width="680" height="5" fill="#c9433a"/>')
    roof = '#3b3d40'
    t.append(f'<path d="M{gx - 470} 330 Q{gx - 420} 352 {gx - 330} 350 L{gx + 330} 350 Q{gx + 420} 352 {gx + 470} 330 '
             f'Q{gx + 400} 318 {gx + 300} 262 L{gx - 300} 262 Q{gx - 400} 318 {gx - 470} 330 Z" fill="{roof}" filter="url(#fine)"/>')
    t.append(f'<path d="M{gx - 455} 334 Q{gx - 415} 360 {gx - 330} 362 L{gx + 330} 362 Q{gx + 415} 360 {gx + 455} 334" fill="none" stroke="#e8e2d4" stroke-width="5"/>')
    # 2층 문루
    t.append(f'<rect x="{gx - 250}" y="200" width="500" height="64" fill="#7e2b20"/>')
    for xx in range(int(gx - 240), int(gx + 250), 80):
        t.append(f'<rect x="{xx}" y="200" width="12" height="64" fill="#5c1d15"/>')
    t.append(f'<rect x="{gx - 260}" y="182" width="520" height="20" fill="#2f7d6d"/><rect x="{gx - 260}" y="192" width="520" height="4" fill="#c9433a"/>')
    t.append(f'<rect x="{gx - 42}" y="206" width="84" height="54" fill="#2b2118" stroke="#c9a96a" stroke-width="4"/>')
    t.append(f'<path d="M{gx - 390} 158 Q{gx - 345} 180 {gx - 260} 178 L{gx + 260} 178 Q{gx + 345} 180 {gx + 390} 158 '
             f'Q{gx + 320} 140 {gx + 200} 70 L{gx - 200} 70 Q{gx - 320} 140 {gx - 390} 158 Z" fill="{roof}" filter="url(#fine)"/>')
    t.append(f'<path d="M{gx - 375} 162 Q{gx - 335} 188 {gx - 260} 190 L{gx + 260} 190 Q{gx + 335} 188 {gx + 375} 162" fill="none" stroke="#e8e2d4" stroke-width="5"/>')
    t.append(f'<rect x="{gx - 210}" y="62" width="420" height="14" rx="6" fill="#2a2c2e"/>')
    g.append(f'<g filter="url(#b2)" transform="translate({gx} 720) scale(0.8) translate({-gx} -720)">' + ''.join(t) + '</g>')
    g.append(f'<rect x="0" y="{H * 0.75:.0f}" width="{W}" height="{H * 0.25:.0f}" fill="#8d8f91" filter="url(#rough)"/>')
    g.append(f'<rect x="0" y="{H * 0.75:.0f}" width="{W}" height="18" fill="#6f7276"/>')
    # 갈색 관광지 안내판
    x0, x1, y0, y1 = 90 + r.randint(0, 50), 640 + r.randint(0, 60), 470 + r.randint(-20, 20), 690
    for xx in (x0 + 70, x1 - 70):
        g.append(f'<rect x="{xx - 14}" y="{y1 - 10}" width="28" height="{H}" fill="url(#alu)"/>')
    g.append(f'<rect x="{x0 + 10}" y="{y0 + 14}" width="{x1 - x0}" height="{y1 - y0}" fill="#000" opacity="0.35" filter="url(#b6)"/>')
    g.append(f'<rect x="{x0}" y="{y0}" width="{x1 - x0}" height="{y1 - y0}" rx="10" fill="#6e4126" stroke="#d9d2c5" stroke-width="6"/>')
    g.append(f'<rect x="{x0}" y="{y0}" width="{x1 - x0}" height="{y1 - y0}" rx="10" fill="url(#hl)"/>')
    g.append(arrow(x1 - 70, (y0 + y1) / 2, 34, 'r', '#ffffff', 12))
    fs = fit(kw, (x1 - x0 - 150) * 0.9, 130)
    cx, base = (x0 + x1 - 110) / 2, (y0 + y1) / 2 + fs * 0.36
    g.append(label(kw, cx, base, fs, '#ffffff', font))
    box = kwbox(kw, cx, base, fs)
    g.append(f'<rect width="{W}" height="{H}" fill="url(#sun)"/>')
    return ''.join(g), box


def airport(r, kw):
    """공항 안: 높은 흰 천장(채광 격자) 아래 매달린 짙은 회색 안내판, 노란 글자·그림 기호·화살표, 흐린 사람들, 반짝이는 바닥."""
    font = r.choice(FONTS[:2])
    g = [defs(r)]
    g.append(f'<rect width="{W}" height="{H}" fill="#e9ecef"/>')
    # 천장: 비스듬한 채광 격자
    g.append(f'<g filter="url(#b2)">')
    for i in range(14):
        x = -300 + i * 140
        g.append(f'<path d="M{x} 0 L{x + 260} 330" stroke="#c7ccd2" stroke-width="5"/>')
    for y in (60, 140, 230):
        g.append(f'<path d="M0 {y} L{W} {y + 20}" stroke="#cfd4d9" stroke-width="4"/>')
    g.append('</g>')
    g.append(f'<rect width="{W}" height="330" fill="#ffffff" opacity="0.35"/>')
    # 멀리 탑승 수속 카운터·벽(흐림)
    g.append(f'<g filter="url(#b14)">'
             f'<rect x="0" y="420" width="{W}" height="220" fill="{r.choice(["#b9c2cb", "#c9ced3", "#aab4be"])}"/>'
             + ''.join(f'<rect x="{x}" y="470" width="110" height="60" fill="#5a6a7c" opacity="0.6"/>' for x in range(40, W, 180))
             + '</g>')
    # 바닥: 반짝이는 타일
    g.append(f'<rect x="0" y="640" width="{W}" height="{H - 640}" fill="{r.choice(["#d8d6d0", "#cfcac2", "#e0ddd6"])}"/>'
             f'<rect x="0" y="640" width="{W}" height="120" fill="#ffffff" opacity="0.35" filter="url(#b14)"/>')
    # 사람들(흐림, 얼굴 없음)
    g.append(f'<g filter="url(#b6)">' + ''.join(
        f'<rect x="{r.randint(0, W)}" y="{r.randint(560, 640)}" width="{r.randint(36, 70)}" height="{r.randint(170, 260)}" rx="28" '
        f'fill="{r.choice(["#333", "#4a5568", "#7a6a5a", "#2d3b4a", "#8b2e2e"])}"/>' for _ in range(r.randint(4, 8))) + '</g>')
    # 매달린 안내판
    x0, x1 = r.randint(90, 170), W - r.randint(90, 170)
    y0, y1 = r.randint(250, 290), r.randint(450, 500)
    for xx in (x0 + 80, x1 - 80):
        g.append(f'<rect x="{xx - 4}" y="0" width="8" height="{y0}" fill="#8a8f94"/>')
    panel = r.choice(['#2b2d30', '#303236', '#26282b'])
    ink = r.choice(['#ffd200', '#ffcf1a'])
    g.append(f'<rect x="{x0 + 10}" y="{y0 + 20}" width="{x1 - x0}" height="{y1 - y0}" fill="#000" opacity="0.25" filter="url(#b14)"/>')
    g.append(f'<rect x="{x0}" y="{y0}" width="{x1 - x0}" height="{y1 - y0}" rx="4" fill="{panel}"/>')
    g.append(f'<rect x="{x0}" y="{y0}" width="{x1 - x0}" height="{y1 - y0}" rx="4" fill="url(#hl)"/>')
    # 그림 기호(흰 네모 안): 철도면 기차, 아니면 여권
    ix, iy, isz = x0 + 40, (y0 + y1) / 2 - 60, 120
    g.append(f'<rect x="{ix}" y="{iy:.0f}" width="{isz}" height="{isz}" rx="10" fill="#ffffff"/>')
    if '철도' in kw or '열차' in kw or '역' in kw:
        g.append(f'<rect x="{ix + 28}" y="{iy + 18:.0f}" width="64" height="70" rx="14" fill="{panel}"/>'
                 f'<rect x="{ix + 38}" y="{iy + 30:.0f}" width="44" height="24" rx="4" fill="#ffffff"/>'
                 f'<circle cx="{ix + 44}" cy="{iy + 72:.0f}" r="6" fill="#ffffff"/><circle cx="{ix + 76}" cy="{iy + 72:.0f}" r="6" fill="#ffffff"/>'
                 f'<path d="M{ix + 36} {iy + 104:.0f} L{ix + 46} {iy + 90:.0f} M{ix + 84} {iy + 104:.0f} L{ix + 74} {iy + 90:.0f}" stroke="{panel}" stroke-width="7"/>')
    else:  # 여권
        g.append(f'<rect x="{ix + 30}" y="{iy + 16:.0f}" width="60" height="88" rx="8" fill="{panel}"/>'
                 f'<circle cx="{ix + 60}" cy="{iy + 52:.0f}" r="17" fill="none" stroke="#ffffff" stroke-width="5"/>'
                 f'<path d="M{ix + 43} {iy + 52:.0f} H{ix + 77} M{ix + 60} {iy + 35:.0f} V{iy + 69:.0f}" stroke="#ffffff" stroke-width="4"/>'
                 f'<rect x="{ix + 44}" y="{iy + 82:.0f}" width="32" height="6" rx="3" fill="#ffffff"/>')
    fs = fit(kw, (x1 - x0 - 330) * 0.95, int((y1 - y0) * 0.5))
    cx, base = (x0 + 190 + x1 - 140) / 2, (y0 + y1) / 2 + fs * 0.36
    g.append(label(kw, cx, base, fs, ink, font, 700))
    g.append(arrow(x1 - 80, (y0 + y1) / 2, 46, r.choice(['l', 'r', 'u']), ink, 14))
    box = kwbox(kw, cx, base, fs)
    g.append(f'<rect width="{W}" height="{H}" fill="url(#sun)"/>')
    return ''.join(g), box


SCENES = {'food': store, 'services': store, 'medical': store, 'transit': transit, 'info': info}
SPECIAL = {'sungnyemun': gate, 'ipguksimsa': airport, 'arex': airport}  # 그 장소 자체가 보여야 자연스러운 항목


def render(svg_body, png):
    p = os.path.join(TMP, 'scene.html')
    open(p, 'w', encoding='utf-8').write(
        f'<html><body style="margin:0"><svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">{svg_body}</svg></body></html>')
    subprocess.run([CHROME, '--headless=new', '--disable-gpu', '--hide-scrollbars', '--force-device-scale-factor=1',
                    f'--window-size={W},{H}', f'--screenshot={png}', 'file://' + p], check=True, capture_output=True, timeout=90)


def camera(png, box, r):
    """찍은 사진처럼: 원근·피사계 심도·렌즈·색감·비네팅·노이즈·JPEG. 반환 (720×540 BGR, 글자 상자 0~1)."""
    img = cv2.imread(png).astype(np.float32) / 255
    yaw, tilt = r.uniform(-0.08, 0.08), r.uniform(0.0, 0.05)
    src = np.float32([[0, 0], [W, 0], [W, H], [0, H]])
    a, b = max(0, yaw), max(0, -yaw)
    dst = np.float32([[W * tilt, H * b], [W * (1 - tilt), H * a], [W, H * (1 - a * 0.6)], [0, H * (1 - b * 0.6)]])
    M = cv2.getPerspectiveTransform(src, dst)
    img = cv2.warpPerspective(img, M, (W, H), borderMode=cv2.BORDER_REFLECT)
    c = 0.08
    x0, y0 = int(W * c), int(H * c)
    img = cv2.resize(img[y0:H - y0, x0:W - x0], (W, H), interpolation=cv2.INTER_CUBIC)
    bx, by, bw, bh = box
    q = cv2.perspectiveTransform(np.float32([[[bx, by], [bx + bw, by], [bx + bw, by + bh], [bx, by + bh]]]), M)[0]
    q = (q - [x0, y0]) * [W / (W - 2 * x0), H / (H - 2 * y0)]
    qx0, qy0 = q[:, 0].min(), q[:, 1].min()
    qx1, qy1 = q[:, 0].max(), q[:, 1].max()
    cy = (qy0 + qy1) / 2
    d = np.abs(np.arange(H) - cy)[:, None] / H
    wgt = np.clip((d - 0.22) * 2.6, 0, 1)[:, :, None].repeat(W, 1)
    img = img * (1 - wgt) + cv2.GaussianBlur(img, (0, 0), r.uniform(2.0, 3.6)) * wgt
    img = cv2.GaussianBlur(img, (0, 0), 0.8)
    img = np.clip(img, 0, 1)
    img = img * img * (3 - 2 * img) * 0.3 + img * 0.7
    img *= np.float32([r.uniform(0.94, 1.0), 1.0, r.uniform(1.0, 1.06)])
    yy, xx = np.mgrid[0:H, 0:W]
    rad = np.sqrt(((xx - W / 2) / W) ** 2 + ((yy - H / 2) / H) ** 2)
    img *= (1 - r.uniform(0.2, 0.4) * rad ** 2)[:, :, None]
    rng = np.random.default_rng(r.randint(0, 1 << 30))
    n = rng.normal(0, 1, (H, W, 1)).astype(np.float32) * 0.016 + rng.normal(0, 1, (H, W, 3)).astype(np.float32) * 0.007
    img = np.clip(img + n * (0.6 + 0.4 * (1 - img)), 0, 1)
    out = cv2.resize((img * 255).astype(np.uint8), (720, 540), interpolation=cv2.INTER_AREA)
    ok, enc = cv2.imencode('.jpg', out, [cv2.IMWRITE_JPEG_QUALITY, 85])
    return cv2.imdecode(enc, 1), (qx0 / W, qy0 / H, (qx1 - qx0) / W, (qy1 - qy0) / H)


def scene_for(e, attempt):
    r = random.Random(int(hashlib.md5(f"{e['id']}#{attempt}".encode()).hexdigest(), 16))
    body, box = (SPECIAL.get(e['id']) or SCENES.get(e['category'], store))(r, e['keyword'])
    png = os.path.join(TMP, f"{e['id']}_raw.png")
    render(body, png)
    return camera(png, box, r)


def main():
    from replace_photo import find_box, norm
    ap = argparse.ArgumentParser()
    ap.add_argument('--only', required=True)
    ap.add_argument('--sample')
    ap.add_argument('--no-build', action='store_true')
    a = ap.parse_args()
    entries = {e['id']: e for e in json.load(open(os.path.join(ROOT, 'app/assets/pack/entries.json'), encoding='utf-8'))['entries']}
    ids = a.only.split(',')
    yml_path = os.path.join(ROOT, 'content/images/images.yaml')
    yml = open(yml_path, encoding='utf-8').read()
    made, kept = [], []
    for eid in ids:
        e = entries[eid]
        got = None
        for attempt in range(4):
            img, box = scene_for(e, attempt)
            tmp = os.path.join(TMP, f'{eid}.png')
            cv2.imwrite(tmp, img)
            if find_box(tmp, [norm(e['keyword'])]):
                got = (img, box)
                break
        if not got:
            kept.append(eid)
            print(f'✗ {eid}({e["keyword"]}): 그린 글자가 안 읽혀 그대로 둠')
            continue
        if a.sample:
            os.makedirs(a.sample, exist_ok=True)
            cv2.imwrite(os.path.join(a.sample, f'{eid}.jpg'), got[0])
            made.append(eid)
            continue
        dst = os.path.join(ROOT, 'content/images', f'{eid}_drawn.webp')
        subprocess.run(['cwebp', '-quiet', '-q', '50', '-m', '6', '-metadata', 'none', tmp, '-o', dst], check=True)
        rec = re.search(r'^- id: img_' + re.escape(eid) + r'_1\n(?:  .*\n)*', yml, re.M)
        if not rec or not re.search(r'^  source: (?:drawn|ai|edited)$', rec.group(0), re.M):
            kept.append(eid)
            print(f'✗ {eid}: 바꿀 drawn/ai/edited 기록이 없다')
            continue
        old = re.search(r'^  file: (\S+)$', rec.group(0), re.M).group(1)
        x, y, w, h = (max(0.0, min(1.0, v)) for v in got[1])
        new = '\n'.join([f'- id: img_{eid}_1', f'  file: {eid}_drawn.webp', '  source: drawn', '  license: own',
                         '  author: "Ganpan"', '  attribution: "Drawn sign (Ganpan) · real photo coming soon"',
                         '  keywordBox: { x: %.3f, y: %.3f, w: %.3f, h: %.3f }' % (x, y, w, h)]) + '\n'
        yml = yml[:rec.start()] + new + yml[rec.end():]
        if old != f'{eid}_drawn.webp':
            try:
                os.remove(os.path.join(ROOT, 'content/images', old))
            except FileNotFoundError:
                pass
        made.append(eid)
    if not a.sample:
        open(yml_path, 'w', encoding='utf-8').write(yml)
    print(f'그린 장면 {len(made)}장, 그대로 {len(kept)}장')
    if made and not a.sample and not a.no_build:
        subprocess.run(['dart', 'run', 'bin/ganpan_content.dart', 'build', '--out', '../../app/assets/pack'],
                       cwd=os.path.join(ROOT, 'content/tools'), check=True)


if __name__ == '__main__':
    main()
