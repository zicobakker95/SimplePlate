"""PlateSimple's pictures for the Mac App Store page, 2880x1800.

    flutter test test/store_shots_test.dart --dart-define=STORE_SHOTS=true --plain-name "art sprout"
    flutter test test/mac/mac_store_shots_test.dart --dart-define=STORE_SHOTS=true
    python store_assets/v2/make_mac_shots.py <out folder> [loc=en,de]

Reads build/store_shots/mac/<loc>_<screen>.png (the 1180x780 window at 2x)
and writes <out folder>/<App Store locale>/NN_name.png: the kitchen table of
make_store_shots.py, the caption of captions.json on one line and the whole
window. There is no barcode picture, because a Mac has no scanner. Runs on
the Mac: the Japanese and Chinese captions use its own fonts. Fails when a
caption shrinks below 70% or a raw picture is missing.

    pip install pillow numpy uharfbuzz freetype-py
"""
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageOps

sys.path.insert(0, str(Path(__file__).resolve().parent))
import textshape  # noqa: E402

sys.modules['frame_localized'] = textshape
import make_store_shots as art  # noqa: E402

art.F_JA = ('/System/Library/Fonts/ヒラギノ角ゴシック W7.ttc', 0)
art.F_ZH = ('/System/Library/Fonts/STHeiti Medium.ttc', 0)

SIZE = (2880, 1800)
WINDOW_W = 2130
TOP = 330
# screen -> (theme, Sprout (pose, side))
SCREENS = {
    '01_today': ('linen', ('happy', 'left')),
    '02_log': ('herb', None),
    '04_detail': ('linen', None),
    '05_recipes': ('herb', None),
    '06_celebrate': ('linen', ('celebrate', 'right')),
    '07_history': ('herb', None),
    '08_dark': ('night', None),
}
ASC = {'en': 'en-US', 'nl': 'nl-NL', 'de': 'de-DE', 'fr': 'fr-FR',
       'es': 'es-ES', 'it': 'it', 'pt': 'pt-BR', 'ja': 'ja', 'tr': 'tr',
       'pl': 'pl', 'zh-Hant': 'zh-Hant'}


def window(raw, dark):
    """The window with its rounded corners and a hairline around it."""
    w, h = WINDOW_W, round(raw.height * WINDOW_W / raw.width)
    img = raw.resize((w, h), Image.LANCZOS).convert('RGBA')
    r = round(w * 0.0125)
    k = 4  # smooth corners
    mask = Image.new('L', (w * k, h * k), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, w * k - 1, h * k - 1), radius=r * k, fill=255)
    img.putalpha(mask.resize((w, h), Image.LANCZOS))
    line = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    ImageDraw.Draw(line).rounded_rectangle((0, 0, w - 1, h - 1), radius=r, width=2,
                                           outline=(255, 255, 255, 46) if dark else (60, 45, 25, 46))
    return Image.alpha_composite(img, line)


def frame(raw, caption, loc, screen):
    W, H = SIZE
    theme, buddy = SCREENS[screen]
    ink, dark = art.THEMES[theme][2], theme == 'night'
    canvas = art.ground(SIZE, theme, screen)
    win = window(raw, dark)
    x = (W - win.width) // 2

    # The plate stays below the caption.
    canvas = art.plate(canvas, W / 2, TOP + 1250, 1235, dark=dark)
    # Japanese and Chinese lines carry a break for the narrow phone.
    text = caption.replace('\n', '' if loc in ('ja', 'zh-Hant') else ' ')
    block, scale = one_line(text, loc, W * 0.86, 150, ink)
    if scale < 0.7:
        art.shrunk.append((loc, screen, round(scale, 2)))
    top = (TOP - block.height) // 2 + 6
    canvas = art.confetti(canvas, sum(map(ord, screen)), n=26, scale=0.55,
                          keep_out=((W - block.width) / 2, top, (W + block.width) / 2, top + block.height))
    pad = 0
    if ink == art.WHITE or dark:
        block, pad = art.with_shadow(block, 12, opacity=60, offset=(0, 6))
    canvas.alpha_composite(block, ((W - block.width) // 2, top - pad))

    win, pad = art.with_shadow(win, 44, opacity=125, offset=(0, 26))
    layer = Image.new('RGBA', SIZE, (0, 0, 0, 0))
    layer.paste(win, (x - pad, TOP - pad))
    canvas = Image.alpha_composite(canvas, layer)

    if buddy:
        pose, side = buddy
        b, pad = art.with_shadow(art.sprout(pose, 380), 14, opacity=70, offset=(0, 12))
        bx = 40 - pad if side == 'left' else W - b.width + pad - 40
        canvas.alpha_composite(b, (bx, H - 380 - 60 - pad))
    return canvas.convert('RGB')


def one_line(text, loc, max_w, px, color):
    fp, idx = art.font_for(loc)
    wide, upem = textshape._adv(text, fp, idx)
    size = min(px, int(max_w * upem / wide))
    line = textshape.render_line(text, fp, idx, size, color)
    if loc == 'zh-Hant':
        line = bolder(line, max(1, round(size * 0.018)), color)
    return line, size / px


def bolder(line, by, color):
    """[line] with strokes [by] px wider on every side: the heaviest Chinese
    font on the Mac is a medium one."""
    big = ImageOps.expand(line.getchannel('A'), by)
    big = big.resize((big.width * 2, big.height * 2), Image.LANCZOS)
    r = by * 2
    wide = big
    for dx in range(-r, r + 1):
        for dy in range(-r, r + 1):
            if (dx or dy) and dx * dx + dy * dy <= r * r + 1:
                wide = ImageChops.lighter(wide, ImageChops.offset(big, dx, dy))
    wide = wide.resize((wide.width // 2, wide.height // 2), Image.LANCZOS)
    out = Image.new('RGBA', wide.size, tuple(color)[:3] + (0,))
    out.putalpha(wide)
    return out


def main(args):
    out = Path([a for a in args if not a.startswith('loc=')][0]).expanduser()
    locs = next((a[4:].split(',') for a in args if a.startswith('loc=')), list(ASC))
    missing = []
    for loc in locs:
        folder = out / ASC[loc]
        folder.mkdir(parents=True, exist_ok=True)
        for n, screen in enumerate(SCREENS, 1):
            path = art.RAW / 'mac' / f'{loc}_{screen}.png'
            if not path.exists():
                missing.append(path.name)
                continue
            img = frame(Image.open(path).convert('RGB'), art.CAPS[loc][screen], loc, screen)
            img.save(folder / f'{n:02d}_{screen[3:]}.png', optimize=True)
        print(loc, 'done', flush=True)
    if missing:
        raise SystemExit('missing raw pictures: ' + ', '.join(missing))
    if art.shrunk:
        raise SystemExit(f'captions shrunk below 70%: {art.shrunk}')


if __name__ == '__main__':
    main(sys.argv[1:])
