"""앱용 한글 글꼴 만들기(D63, 앱 크기 예산 설계서 6.1).

design/fonts/IBMPlexSansKR-*.ttf(원본, OFL) → app/assets/fonts/GanpanSansKR-*.ttf
- 글자: KS X 1001 한글 2,350자 + 콘텐츠·UI 문구에 나오는 모든 글자 + 라틴·문장부호·화살표 등
- IBM Plex의 예약 글꼴 이름 "Plex"는 수정본에 쓸 수 없어(OFL 1.1 §3) 이름 표를 "Ganpan Sans KR"로 바꾼다.
  저작권·라이선스 고지는 그대로 둔다.
사용: python3 tool/subset_fonts.py  (fonttools 필요)
"""
import glob, json, os, sys

sys.path.append(os.path.expanduser('~/Library/Python/3.9/lib/python/site-packages'))
from fontTools import subset
from fontTools.ttLib import TTFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
NEW = 'Ganpan Sans KR'

def chars():
    cs = set()
    for b1 in range(0xB0, 0xC9):  # KS X 1001 한글 2,350자
        for b2 in range(0xA1, 0xFF):
            try:
                cs.add(bytes([b1, b2]).decode('euc-kr'))
            except UnicodeDecodeError:
                pass
    for pat in ['content/entries/*.yaml', 'content/categories.yaml', 'content/stops*.yaml', 'content/stops/*.yaml',
                'app/lib/l10n/*.arb', 'app/assets/pack/*.json', 'app/lib/**/*.dart']:
        for f in glob.glob(os.path.join(ROOT, pat), recursive=True):
            cs.update(open(f, encoding='utf-8').read())
    ranges = [(0x20, 0x7E), (0xA0, 0x17F), (0x2010, 0x206F), (0x2190, 0x21FF), (0x2460, 0x24FF), (0x25A0, 0x25FF),
              (0x2600, 0x27BF), (0x3000, 0x303F), (0x3131, 0x318E), (0xFF01, 0xFF5E), (0x20A9, 0x20A9)]
    for a, b in ranges:
        cs.update(chr(c) for c in range(a, b + 1))
    return ''.join(sorted(c for c in cs if c.isprintable() or c == ' '))

def rename(font, style):
    for rec in font['name'].names:
        if rec.nameID in (1, 16):
            rec.string = NEW
        elif rec.nameID == 4:
            rec.string = f'{NEW} {style}'
        elif rec.nameID == 6:
            rec.string = f'GanpanSansKR-{style}'
        elif rec.nameID == 3:
            rec.string = f'GanpanSansKR-{style};subset of IBM Plex Sans KR'

def main():
    text = chars()
    for style in ['Regular', 'Bold']:
        src = os.path.join(ROOT, f'design/fonts/IBMPlexSansKR-{style}.ttf')
        dst = os.path.join(ROOT, f'app/assets/fonts/GanpanSansKR-{style}.ttf')
        opts = subset.Options()
        opts.layout_features = ['*']
        opts.name_IDs = ['*']
        opts.name_languages = ['*']
        opts.notdef_outline = True
        font = TTFont(src)
        sub = subset.Subsetter(opts)
        sub.populate(text=text)
        sub.subset(font)
        rename(font, style)
        font.save(dst)
        print(f'{style}: {os.path.getsize(src)//1024}KB → {os.path.getsize(dst)//1024}KB ({len(text)} chars)')

main()
