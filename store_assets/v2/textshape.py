"""Shaped caption lines for the store frames (vendored from Streaks store_assets/v2/frame_localized.py).

A self-contained copy of the two helpers make_store_shots.py used from
Z:/Github/night/frame_localized.py (which only exists on the Windows art PC),
so the framer runs on the Mac mini too. HarfBuzz shapes the text (kerning,
joined right-to-left Arabic, Devanagari conjuncts and matras, CJK) and
FreeType rasterises the glyphs.

    pip install pillow uharfbuzz freetype-py
"""
import re

import freetype
import uharfbuzz as hb
from PIL import Image

_AR = re.compile(r'[\u0600-\u06ff\u0750-\u077f\u08a0-\u08ff\ufb50-\ufdff\ufe70-\ufeff]')
_LATIN_RUN = re.compile(r'[A-Za-z0-9][A-Za-z0-9 .:+-]*[A-Za-z0-9]|[A-Za-z0-9]|[^A-Za-z0-9]+')
_faces = {}


def _hb_font(fp, idx):
    key = (str(fp), idx)
    if key not in _faces:
        face = hb.Face(hb.Blob.from_file_path(str(fp)), idx)
        font = hb.Font(face)
        font.scale = (face.upem, face.upem)
        _faces[key] = (font, face.upem)
    return _faces[key]


def _shape1(text, fp, idx, direction=None):
    font, upem = _hb_font(fp, idx)
    buf = hb.Buffer()
    buf.add_str(text)
    buf.guess_segment_properties()
    if direction:
        buf.direction = direction
    hb.shape(font, buf, {'kern': True, 'liga': True})
    return list(buf.glyph_infos), list(buf.glyph_positions), upem


def _shape(text, fp, idx):
    """HarfBuzz shaping with a minimal bidi pass: inside Arabic text, Latin
    runs and digits (e.g. "SOS", "16:8") are shaped left to right on their
    own and the runs are laid out right to left."""
    if not _AR.search(text) or not re.search(r'[A-Za-z0-9]', text):
        return _shape1(text, fp, idx)
    infos, poss, upem = [], [], 1
    for run in reversed(_LATIN_RUN.findall(text)):
        ltr = bool(re.match(r'[A-Za-z0-9]', run))
        i, p, upem = _shape1(run, fp, idx, 'ltr' if ltr else 'rtl')
        infos += i
        poss += p
    return infos, poss, upem


def _adv(text, fp, idx=0):
    """(advance in font units, units per em) of one shaped line."""
    _, p, upem = _shape(text, fp, idx)
    return sum(x.x_advance for x in p), upem


def render_line(text, fp, idx, px, color):
    """One shaped line at [px] pixels per em as a tight-width RGBA image
    (3 px transparent padding on each side, ascender to descender high)."""
    infos, poss, upem = _shape(text, fp, idx)
    scale = px / upem
    ft = freetype.Face(str(fp), index=idx)
    ft.set_pixel_sizes(0, px)
    asc = ft.size.ascender / 64.0
    desc = -ft.size.descender / 64.0
    pen, placed = 0.0, []
    for inf, pos in zip(infos, poss):
        placed.append((inf.codepoint, pen + pos.x_offset * scale, pos.y_offset * scale))
        pen += pos.x_advance * scale
    W, H = int(round(pen)) + 6, int(round(asc + desc)) + 6
    img = Image.new('RGBA', (max(W, 1), max(H, 1)), (0, 0, 0, 0))
    base = int(round(asc)) + 3
    rgb = tuple(color)[:3]
    for gid, dx, dy in placed:
        ft.load_glyph(gid, freetype.FT_LOAD_RENDER | freetype.FT_LOAD_TARGET_LIGHT)
        b = ft.glyph.bitmap
        if b.width == 0 or b.rows == 0:
            continue
        buf = bytes(b.buffer)
        if b.pitch != b.width:
            buf = b''.join(buf[r * b.pitch:r * b.pitch + b.width] for r in range(b.rows))
        g = Image.new('RGBA', (b.width, b.rows), rgb + (0,))
        g.putalpha(Image.frombytes('L', (b.width, b.rows), buf))
        img.alpha_composite(g, (int(round(dx)) + ft.glyph.bitmap_left + 3,
                                base - ft.glyph.bitmap_top - int(round(dy))))
    return img
