# Voltwise animated intro: renders frames (moving cursor, panel/window animations), synthesises music + click sounds,
# mixes with the voice-over (audio/*.wav from tts.py) and muxes everything into voltwise-intro-animated.mp4.
#   python render.py                 full render
#   python render.py --still 3,12,40 save PNG stills at those global times (seconds) into stills/
import os, sys, json, math, subprocess, wave
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from segments import SEGMENTS
IMG = os.path.join(HERE, "..", "..", "docs", "images")
AS = os.path.join(HERE, "assets")
W, H, FPS = 1920, 1080, 30
YEL, BLUE, GRN, RED, AMB = (255, 205, 60), (10, 132, 255), (50, 215, 75), (255, 69, 58), (255, 159, 10)
FD = "/usr/share/fonts/opentype/inter/"

def F(sz, w="r"):
    return ImageFont.truetype(FD + {"r": "Inter-Regular.otf", "m": "InterDisplay-Medium.otf", "b": "InterDisplay-Bold.otf"}[w], sz)

# ---------- easing ----------
def clamp(x): return 0.0 if x < 0 else 1.0 if x > 1 else x
def eo(x): x = clamp(x); return 1 - (1 - x) ** 3
def eio(x): x = clamp(x); return 3 * x * x - 2 * x ** 3
def prog(t, a, d): return clamp((t - a) / d)
def pop(x):
    x = clamp(x)
    return 0.0 if x <= 0 else 1 - math.exp(-7 * x) * math.cos(11 * x)

# ---------- assets ----------
def make_bg():
    y, x = np.mgrid[0:H, 0:W].astype(np.float32)
    t = y / H
    base = np.stack([14 + 12 * t, 24 + 22 * t, 50 + 44 * t], -1)
    d = np.sqrt(((x - W * 0.5) / W) ** 2 + ((y - H * 0.45) / H) ** 2)
    glow = np.clip(1 - d * 1.5, 0, 1)[..., None] * np.array([14, 26, 48])
    return Image.fromarray(np.clip(base + glow, 0, 255).astype(np.uint8), "RGB")
BG = make_bg()

def rmask(size, r):
    m = Image.new("L", size, 0); ImageDraw.Draw(m).rounded_rectangle([0, 0, size[0] - 1, size[1] - 1], r, fill=255); return m

def load(p): return Image.open(p).convert("RGBA")
def scaled(im, s): return im.resize((max(1, int(im.width * s)), max(1, int(im.height * s))), Image.LANCZOS)

def neutral(im):
    # remove the wallpaper's red tint from the screenshot: grey everything except the blue "Automatic" button
    a = np.asarray(im).astype(np.float32); r, g, b = a[..., 0], a[..., 1], a[..., 2]
    blue = (b > r + 50)[..., None]
    lum = (0.3 * r + 0.59 * g + 0.11 * b)[..., None]
    grey = np.repeat(lum, 3, -1) * 0.9 + 6
    out = a.copy(); out[..., :3] = np.where(blue, a[..., :3], grey)
    return Image.fromarray(out.astype(np.uint8), "RGBA")
NATIVE_MENU = scaled(neutral(load(f"{AS}/native-menu.png")), 1.2)
NATIVE_PILL = scaled(neutral(load(f"{AS}/native-pill.png")), 1.8)
MS = load(f"{IMG}/menubar-states.png")
def crop(b): return MS.crop(b)
GAUGE = [crop(b) for b in [(120, 314, 392, 402), (464, 314, 736, 402), (814, 314, 1074, 402), (1152, 314, 1424, 402), (1456, 314, 1808, 402)]]
BATT = [crop(b) for b in [(98, 602, 414, 690), (442, 602, 758, 690), (792, 602, 1096, 690), (1130, 602, 1434, 690), (1436, 602, 1830, 690)]]
for lst in (GAUGE, BATT):
    for i, im in enumerate(lst):
        m = rmask(im.size, 26); a = Image.new("L", im.size, 0); a.paste(m); im.putalpha(a)
PILL_V = scaled(GAUGE[0], 0.8)

# panel (with the toggle drawn ON for after the click)
PANEL_BASE = load(f"{IMG}/panel.png")
PANEL_ON = PANEL_BASE.copy()
_d = ImageDraw.Draw(PANEL_ON)
_d.rounded_rectangle([590, 470, 666, 514], 22, fill=(10, 132, 255, 255)); _d.ellipse([628, 474, 662, 510], fill="white")
PS = 0.8
PANEL = scaled(PANEL_BASE, PS); PANEL_ONS = scaled(PANEL_ON, PS)

# dashboard windows
DWS = 0.82
WIN = []
for n in ["history", "sessions", "health", "battery-check", "settings"]:
    c = load(f"{IMG}/dashboard-{n}.png").crop((48, 48, 1608, 1224))
    c.putalpha(rmask(c.size, 42))
    WIN.append(scaled(c, DWS))
WW, WH = WIN[0].size
WL, WT = 960 - WW // 2, 540 - WH // 2
def win_pt(ix, iy): return (WL + (ix - 48) * DWS, WT + (iy - 48) * DWS)
_sh = Image.new("RGBA", (WW + 160, WH + 160), (0, 0, 0, 0))
ImageDraw.Draw(_sh).rounded_rectangle([80, 100, WW + 80, WH + 100], 42, fill=(0, 0, 0, 150))
WIN_SHADOW = _sh.filter(ImageFilter.GaussianBlur(30))
TABX = [408, 603, 793, 1013, 1243]
ICON = scaled(load(f"{IMG}/icon.png"), 1.25)

# cursor
def make_cursor():
    k = 6; pts = [(0, 0), (0, 17), (4.2, 13.2), (7.2, 20.5), (10.2, 19.2), (7.2, 12.2), (12.6, 12.2)]
    im = Image.new("RGBA", (22 * k, 26 * k), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    p = [(x * k + 2 * k, y * k + 2 * k) for x, y in pts]
    d.polygon(p, fill=(255, 255, 255, 255), outline=(20, 20, 20, 255), width=int(1.3 * k))
    sh = Image.new("RGBA", im.size, (0, 0, 0, 0)); ImageDraw.Draw(sh).polygon([(x + 3, y + 5) for x, y in p], fill=(0, 0, 0, 110))
    sh = sh.filter(ImageFilter.GaussianBlur(5)); sh.alpha_composite(im)
    return sh.resize((int(sh.width / k * 2.0), int(sh.height / k * 2.0)), Image.LANCZOS)
CURSOR = make_cursor()
CUR_OFF = (4, 4)  # tip offset inside sprite

# ---------- sprite cache ----------
_cache = {}
def cached(key, fn):
    if key not in _cache: _cache[key] = fn()
    return _cache[key]

def text_sprite(text, font, fill):
    def mk():
        d = ImageDraw.Draw(Image.new("RGBA", (1, 1)))
        l, t, r, b = d.textbbox((0, 0), text, font=font)
        im = Image.new("RGBA", (r - l + 8, b - t + 16), (0, 0, 0, 0))
        ImageDraw.Draw(im).text((4 - l, 8 - t), text, font=font, fill=fill)
        return im
    return cached(("t", text, id(font), fill), mk)

def ring_sprite(w, h, color=YEL):
    def mk():
        im = Image.new("RGBA", (w + 80, h + 80), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
        d.rounded_rectangle([40, 40, w + 40, h + 40], 20, outline=color + (255,), width=6)
        g = im.filter(ImageFilter.GaussianBlur(10)); g.alpha_composite(im); return g
    return cached(("ring", w, h, color), mk)

def chip_sprite(label, sub, state, w=760, h=118, active=False):
    def mk():
        im = Image.new("RGBA", (w, h), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
        fill = (255, 205, 60, 40) if active else (255, 255, 255, 22)
        outl = YEL + (255,) if active else (255, 255, 255, 50)
        d.rounded_rectangle([0, 0, w - 1, h - 1], 28, fill=fill, outline=outl, width=3)
        cx, cy = 62, h // 2
        if state == "q":
            d.ellipse([cx - 28, cy - 28, cx + 28, cy + 28], fill=AMB + (255,)); d.text((cx, cy), "?", font=F(38, "b"), fill="white", anchor="mm")
        elif state == "x":
            d.ellipse([cx - 28, cy - 28, cx + 28, cy + 28], fill=RED + (255,))
            d.line([cx - 11, cy - 11, cx + 11, cy + 11], fill="white", width=6); d.line([cx - 11, cy + 11, cx + 11, cy - 11], fill="white", width=6)
        else:
            d.ellipse([cx - 28, cy - 28, cx + 28, cy + 28], fill=GRN + (255,))
            d.line([cx - 12, cy + 1, cx - 3, cy + 10, cx + 13, cy - 9], fill="white", width=7, joint="curve")
        if sub:
            d.text((120, cy - 18), label, font=F(38, "m"), fill="white", anchor="lm")
            d.text((120, cy + 26), sub, font=F(27), fill=(255, 140, 130) if state == "x" else (200, 210, 235), anchor="lm")
        else:
            d.text((120, cy), label, font=F(38, "m"), fill="white", anchor="lm")
        return im
    return cached(("chip", label, sub, state, w, h, active), mk)

_dim = {}
def dim_mask(level):
    k = int(level * 16)
    if k not in _dim: _dim[k] = Image.new("L", (W, H), int(255 * k / 16))
    return _dim[k]

# ---------- canvas ----------
class Cv:
    def __init__(s): s.im = BG.copy()
    def put(s, img, cx, cy, sc=1.0, al=1.0):
        if al <= 0.004 or sc <= 0.02: return
        if abs(sc - 1) > 1e-3: img = img.resize((max(1, int(img.width * sc)), max(1, int(img.height * sc))), Image.BILINEAR)
        if al < 0.995:
            a = img.getchannel("A").point([int(i * al) for i in range(256)]); img = img.copy(); img.putalpha(a)
        s.im.paste(img, (int(cx - img.width / 2), int(cy - img.height / 2)), img)
    def text(s, text, x, y, font, fill=(255, 255, 255), al=1.0, anchor="c"):
        sp = text_sprite(text, font, fill)
        cx = x + (sp.width / 2 if anchor == "l" else 0)
        s.put(sp, cx, y, al=al)
    def ring(s, x0, y0, x1, y1, al=1.0, color=YEL, pad=10):
        w, h = int(x1 - x0 + 2 * pad), int(y1 - y0 + 2 * pad)
        s.put(ring_sprite(w, h, color), (x0 + x1) / 2, (y0 + y1) / 2, al=al)
    def line(s, p0, p1, al=1.0):
        ov = Image.new("RGBA", (W, H), (0, 0, 0, 0)) if False else None
        x0, y0, x1, y1 = int(min(p0[0], p1[0])) - 20, int(min(p0[1], p1[1])) - 20, int(max(p0[0], p1[0])) + 20, int(max(p0[1], p1[1])) + 20
        im = Image.new("RGBA", (x1 - x0, y1 - y0), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
        d.line([(p0[0] - x0, p0[1] - y0), (p1[0] - x0, p1[1] - y0)], fill=YEL + (255,), width=4)
        d.ellipse([p1[0] - x0 - 8, p1[1] - y0 - 8, p1[0] - x0 + 8, p1[1] - y0 + 8], fill=YEL + (255,))
        s.put(im, (x0 + x1) / 2, (y0 + y1) / 2, al=al)
    def dim(s, level):
        if level > 0.02: s.im.paste((0, 0, 0), (0, 0), dim_mask(level))
    def cursor(s, x, y, al=1.0):
        s.put(CURSOR, x - CUR_OFF[0] + CURSOR.width / 2, y - CUR_OFF[1] + CURSOR.height / 2, al=al)
    def ripple(s, x, y, p):
        if p <= 0 or p >= 1: return
        r = 10 + 46 * eo(p); a = int(200 * (1 - p))
        im = Image.new("RGBA", (140, 140), (0, 0, 0, 0)); ImageDraw.Draw(im).ellipse([70 - r, 70 - r, 70 + r, 70 + r], outline=(255, 255, 255, a), width=4)
        s.put(im, x, y)

def path(t, pts):
    if t <= pts[0][0]: return pts[0][1], pts[0][2]
    for (t0, x0, y0), (t1, x1, y1) in zip(pts, pts[1:]):
        if t <= t1:
            k = eio((t - t0) / max(1e-6, t1 - t0)); return x0 + (x1 - x0) * k, y0 + (y1 - y0) * k
    return pts[-1][1], pts[-1][2]

def draw_cursor(cv, t, pts, clicks=(), al=1.0):
    x, y = path(t, pts)
    cv.cursor(x, y, al)
    for c in clicks: cv.ripple(x if abs(t - c) < 1 else x, y, (t - c) / 0.5)
    # slight "press" is shown via the ripple only

# =============== SCENES (t = seconds since scene start; each is valid for any t, so end states are well-defined) ===============
def sc_s1(t, cv, D):
    cv.put(NATIVE_PILL, 960, 150)
    mp = eo(prog(t, 2.25, 0.5))
    cv.put(NATIVE_MENU, 960, 570, sc=0.95 + 0.05 * mp, al=mp)
    cp = prog(t, 2.0, 0.25); cv.put(NATIVE_PILL, 960, 150, sc=1 + 0.05 * math.sin(cp * math.pi) if 0 < cp < 1 else 1, al=1)
    mx, my = 592, 264
    for a, b, rect in [(4.3, 5.4, (825, 103, 1095, 197)), (5.4, 6.8, (mx + 14 * 1.2, my + 140 * 1.2, mx + 600 * 1.2, my + 365 * 1.2)), (6.8, 8.6, (mx + 14 * 1.2, my + 445 * 1.2, mx + 600 * 1.2, my + 505 * 1.2))]:
        al = eo(prog(t, a, 0.25)) * (1 - eo(prog(t, b - 0.25, 0.25)))
        cv.ring(*rect, al=al)
    pts = [(0, 1500, 900), (1.9, 962, 165), (4.1, 962, 165), (5.7, 1000, 470), (7.0, 1000, 835)]
    draw_cursor(cv, t, pts, clicks=[2.0])

def s1_cursor_end(): return (1000, 835)

def sc_s2(t, cv, D):
    sh = eio(prog(t, 0.0, 0.8)); mx = 960 - 400 * sh
    cv.put(NATIVE_PILL, mx, 150); cv.put(NATIVE_MENU, mx, 570)
    items = [("Time left", 0.9, 6.0, "Not in this menu"), ("Battery health", 2.5, 6.3, "Hidden in System Settings"), ("Cycle count", 4.1, 6.6, "Buried in System Information")]
    for k, (lab, ta, tx, sub) in enumerate(items):
        y = 270 + k * 150; x = 1370 + 40 * (1 - eo(prog(t, ta, 0.4)))
        al = eo(prog(t, ta, 0.4))
        if t < tx: cv.put(chip_sprite(lab, "", "q"), x, y, al=al)
        else:
            f = pop(prog(t, tx, 0.5)); cv.put(chip_sprite(lab, sub, "x"), 1370, y, sc=0.96 + 0.04 * f, al=1)
    ta = 8.4
    if t > ta - 0.1:
        al = eo(prog(t, ta, 0.4)); cv.put(chip_sprite("Temperature", "Not shown anywhere", "x"), 1370 + 40 * (1 - al), 270 + 3 * 150, al=al)
    off = -(960 - mx)
    c0 = (1000 + off, 835)
    pts = [(0, c0[0], c0[1]), (0.8, 560 + 440 - 400 + 0, 835), (1.4, 1030, 300), (2.9, 1030, 450), (4.4, 1030, 600), (8.6, 1030, 750)]
    pts[0] = (0, 1000 + off, 835)
    x, y = path(t, pts)
    if t < 0.8: x, y = 1000 + off + (0 if False else 0), 835
    cv.cursor(x, y)

def sc_s3(t, cv, D):
    f = 1 - eo(prog(t, 0.0, 0.5))
    if f > 0.01:
        cv.put(NATIVE_PILL, 560, 150, al=f); cv.put(NATIVE_MENU, 560, 570, al=f)
        for k in range(4): cv.put(chip_sprite(["Time left", "Battery health", "Cycle count", "Temperature"][k], "x", "x"), 1370, 270 + k * 150, al=f)
    p = pop(prog(t, 0.45, 0.8))
    cv.put(ICON, 960, 330, sc=max(0.01, p), al=clamp(p * 2))
    cv.text("Voltwise", 960, 590, F(128, "b"), al=eo(prog(t, 1.0, 0.5)))
    cv.text("Everything about your battery, in one place", 960, 720, F(52), (170, 200, 255), al=eo(prog(t, 1.6, 0.5)))

def sc_s4(t, cv, D):
    cv.text("Pick the icon you like", 960, 130, F(76, "b"), al=eo(prog(t, 0.1, 0.4)))
    cv.text("Voltwise gauge", 110, 300, F(32, "m"), (150, 165, 195), al=eo(prog(t, 0.4, 0.4)), anchor="l")
    cv.text("Battery, like macOS", 110, 585, F(32, "m"), (150, 165, 195), al=eo(prog(t, 1.2, 0.4)), anchor="l")
    xs = [220, 590, 960, 1330, 1700]; labs = ["Plenty left", "Below half", "Low", "Charging", "Low Power Mode"]
    for k in range(5):
        for row, (lst, y, t0) in enumerate([(GAUGE, 410, 0.6), (BATT, 700, 1.4)]):
            ta = t0 + k * 0.14; p = pop(prog(t, ta, 0.6))
            cv.put(lst[k], xs[k], y, sc=max(0.01, p), al=clamp(p * 2))
            cv.text(labs[k], xs[k], y + 90, F(30), (190, 200, 225), al=eo(prog(t, ta + 0.2, 0.4)))
    # highlights: colours (pills 0-2 row 1), then the leaf (both rows)
    for k, (a, b) in enumerate([(2.0, 2.7), (2.6, 3.3), (3.0, 3.6)]):
        al = eo(prog(t, a, 0.2)) * (1 - eo(prog(t, b, 0.2)))
        cv.ring(xs[k] - 140, 410 - 46, xs[k] + 140, 410 + 46, al=al, color=GRN if k == 0 else (YEL if k == 1 else RED))
    al = eo(prog(t, 3.8, 0.3)); cv.ring(xs[4] - 182, 410 - 46, xs[4] + 182, 410 + 46, al=al); cv.ring(xs[4] - 200, 700 - 46, xs[4] + 200, 700 + 46, al=al)
    pts = [(0, 1100, 900), (1.0, 1100, 760), (2.0, xs[0] + 40, 420), (2.6, xs[1] + 40, 420), (3.1, xs[2] + 40, 420), (3.6, xs[3] + 40, 420), (4.2, xs[4] - 60, 425)]
    draw_cursor(cv, t, pts, clicks=[2.1, 4.25], al=eo(prog(t, 0.6, 0.3)))

PCX, PCY = 1330, 560
PLEFT, PTOP = PCX - PANEL.width // 2, PCY - PANEL.height // 2
def ppt(x, y, cx=PCX): return (cx - PANEL.width // 2 + x * PS, PTOP + y * PS)
REGIONS = [("Time left", (270, 50, 690, 140)), ("Battery health", (38, 182, 242, 300)), ("Cycle count", (258, 182, 462, 300)), ("Temperature", (478, 182, 682, 300)),
           ("Power use in watts", (38, 316, 242, 434)), ("Low Power Mode switch", (38, 462, 682, 522)), ("Apps using the most power", (38, 830, 682, 985))]
S5T = [1.9, 3.2, 4.1, 4.8, 5.9, 7.2, 8.7]
def sc_s5(t, cv, D):
    pill = (PCX, 48)
    cv.put(PILL_V, *pill)
    op = eo(prog(t, 1.1, 0.45))
    on = t > 7.9
    if op > 0: cv.put(PANEL_ONS if on else PANEL, PCX, PCY - 18 * (1 - op), sc=0.94 + 0.06 * op, al=op)
    act = -1
    for k, ta in enumerate(S5T):
        if t >= ta: act = k
    for k, ta in enumerate(S5T):
        if t < ta: continue
        a = eo(prog(t, ta, 0.4)); cy = 175 + k * 118
        cv.put(chip_sprite(REGIONS[k][0], "", "ok", w=640, h=96, active=(k == act)), 520 - 40 * (1 - a), cy, al=a)
    if act >= 0:
        r = REGIONS[act][1]; p0 = ppt(r[0], r[1]); p1 = ppt(r[2], r[3])
        al = eo(prog(t, S5T[act], 0.3)) * (1 - eo(prog(t, S5T[act + 1] - 0.3, 0.3)) if act + 1 < len(S5T) else 1)
        cv.ring(p0[0], p0[1], p1[0], p1[1], al=al, pad=6)
        cv.line((840, 175 + act * 118), (p0[0] - 6, (p0[1] + p1[1]) / 2), al=al * 0.9)
    tg = ppt(642, 492)
    pts = [(0, 1500, 900), (0.9, PCX, 52)] + [(7.4, *tg)] + [(8.7, 1280, 905)]
    cx, cy = path(t, pts)
    cv.cursor(cx, cy); cv.ripple(PCX, 55, (t - 1.0) / 0.5); cv.ripple(tg[0], tg[1], (t - 7.8) / 0.5)

def sc_s6(t, cv, D):
    sh = eio(prog(t, 0.0, 0.7)); px = PCX - (PCX - 960) * sh
    ch = 1 - eo(prog(t, 0, 0.35))
    cv.put(PILL_V, px, 48, al=1 - eo(prog(t, 1.9, 0.4)))
    if t < 2.4 + 0.1:
        cv.put(PANEL_ONS, px, PCY, al=1 - eo(prog(t, 1.9, 0.5)))
    if ch > 0.01:
        for k in range(7): cv.put(chip_sprite(REGIONS[k][0], "", "ok", w=640, h=96), 520, 175 + k * 118, al=ch)
    btn = (960 - 288 + 186 * PS, PTOP + 1075 * PS)
    pts = [(0, 1280, 905), (1.3, *btn)]
    cx, cy = path(t, pts)
    wp = pop(prog(t, 1.7, 0.8))
    if wp > 0.01:
        cv.put(WIN_SHADOW, 960, 540 + 24, sc=max(0.02, wp), al=clamp(wp))
        cv.put(WIN[0], 960, 540, sc=max(0.02, wp), al=clamp(wp * 1.5))
    cv.cursor(cx, cy); cv.ripple(btn[0], btn[1], (t - 1.5) / 0.5)

def draw_win(cv, a, b, p, dimv=0.0):
    cv.put(WIN_SHADOW, 960, 564); cv.put(WIN[a], 960, 540)
    if b != a and p > 0:
        e = eo(p); cv.put(WIN[b], 960 + 36 * (1 - e), 540, al=e)

BTN6 = (960 - 288 + 186 * PS, PTOP + 1075 * PS)
def dash(t, cv, prev, cur, pts, clicks, tab_t=None, rings=()):
    p = prog(t, tab_t, 0.5) if tab_t is not None else 1.0
    draw_win(cv, prev, cur, p)
    for (a, b, rect) in rings:
        al = eo(prog(t, a, 0.25)) * (1 - eo(prog(t, b - 0.25, 0.25)))
        r = [win_pt(rect[0], rect[1]), win_pt(rect[2], rect[3])]
        cv.ring(r[0][0], r[0][1], r[1][0], r[1][1], al=al, pad=8)
    x, y = path(t, pts); cv.cursor(x, y)
    for c in clicks: cv.ripple(x, y, (t - c) / 0.5)

def tabpt(k): return win_pt(TABX[k], 157)
def sc_s7(t, cv, D):
    pts = [(0, *BTN6), (1.0, *win_pt(300, 365)), (2.0, *win_pt(300, 365)), (2.6, *win_pt(160, 515)), (3.8, *win_pt(1460, 745)), (4.4, *win_pt(1460, 745))]
    dash(t, cv, 0, 0, pts, [], None, rings=[(0.9, 2.1, (80, 322, 1130, 400)), (2.2, 4.6, (100, 490, 1480, 770))])
def sc_s8(t, cv, D):
    a, b = tabpt(1)
    pts = [(0, *win_pt(1460, 745)), (0.45, a, b), (1.2, *win_pt(700, 375)), (2.5, *win_pt(700, 375)), (4.0, *win_pt(700, 600)), (5.4, *win_pt(1400, 380)), (6.2, *win_pt(1463, 262))]
    dash(t, cv, 0, 1, pts, [0.5], 0.55, rings=[(1.6, 3.6, (88, 335, 1568, 430)), (5.8, 7.4, (1360, 232, 1568, 284))])
def sc_s9(t, cv, D):
    a, b = tabpt(2); pts = [(0, *tabpt(1)), (0.45, a, b), (1.4, *win_pt(250, 345)), (2.0, *win_pt(250, 345)), (2.8, *win_pt(1000, 346)), (3.6, *win_pt(260, 590))]
    dash(t, cv, 1, 2, pts, [0.5], 0.55, rings=[(1.1, 2.6, (100, 250, 400, 430)), (2.6, 3.5, (470, 330, 1535, 362)), (3.5, 5.2, (88, 494, 1568, 662))])
def sc_s10(t, cv, D):
    a, b = tabpt(3); pts = [(0, *tabpt(2)), (0.45, a, b), (1.5, *win_pt(300, 385)), (2.6, *win_pt(300, 385)), (4.0, *win_pt(1409, 1049))]
    dash(t, cv, 2, 3, pts, [0.5], 0.55, rings=[(1.1, 2.7, (90, 325, 1080, 460)), (3.1, 5.4, (1250, 1020, 1568, 1080))])
def sc_s11(t, cv, D):
    a, b = tabpt(4); pts = [(0, *tabpt(3)), (0.45, a, b), (1.3, *win_pt(1200, 315)), (2.6, *win_pt(1200, 900))]
    dash(t, cv, 3, 4, pts, [0.5], 0.55, rings=[(1.2, 3.0, (845, 440, 1568, 955))])

BANNERS = [("Battery low", "15% left. Plug in your Mac.", 1.0), ("Time to unplug", "Your Mac is at 80%.", 2.2), ("Battery running hot", "Let your Mac cool down.", 3.2)]
def banner(title, body):
    def mk():
        im = Image.new("RGBA", (680, 128), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
        d.rounded_rectangle([0, 0, 679, 127], 30, fill=(46, 46, 52, 245), outline=(255, 255, 255, 40), width=2)
        ic = scaled(load(f"{IMG}/icon.png"), 0.34); im.alpha_composite(ic, (26, 20))
        d.text((130, 46), title, font=F(34, "b"), fill="white", anchor="lm"); d.text((130, 88), body, font=F(28), fill=(205, 208, 220), anchor="lm")
        return im
    return cached(("ban", title), mk)
def sc_s12(t, cv, D):
    dv = eo(prog(t, 4.3, 0.5))
    wal = 1 - dv
    if wal > 0.01:
        cv.put(WIN_SHADOW, 960, 564, al=wal); cv.put(WIN[4], 960, 540, al=wal)
        cv.dim(0.45 * eo(prog(t, 0.4, 0.5)) * wal)
    for k, (ti, bo, ta) in enumerate(BANNERS):
        a = eo(prog(t, ta, 0.5)) * (1 - eo(prog(t, 4.0, 0.4)))
        if a > 0.01: cv.put(banner(ti, bo), 1450 + 90 * (1 - eo(prog(t, ta, 0.5))), 190 + k * 160, al=a)
    e = eo(prog(t, 4.5, 0.5))
    if e > 0.01:
        p = pop(prog(t, 4.5, 0.8)); cv.put(ICON, 960, 300, sc=max(0.01, p), al=clamp(p * 2))
        cv.text("Voltwise", 960, 560, F(120, "b"), al=eo(prog(t, 5.0, 0.5)))
        cv.text("Free and open source", 960, 680, F(56), (170, 200, 255), al=eo(prog(t, 5.8, 0.5)))
        cv.text("github.com/drlahori/voltwise", 960, 790, F(54, "m"), YEL, al=eo(prog(t, 6.6, 0.5)))
        cv.text("macOS 13 or later  ·  MIT licence", 960, 880, F(34), (130, 150, 190), al=eo(prog(t, 7.2, 0.5)))

SCENES = [("s1", sc_s1), ("s2", sc_s2), ("s3", sc_s3), ("s4", sc_s4), ("s5", sc_s5), ("s6", sc_s6), ("s7", sc_s7), ("s8", sc_s8), ("s9", sc_s9), ("s10", sc_s10), ("s11", sc_s11), ("s12", sc_s12)]
LEAD = {"s1": 0.9}; TAIL = {"s12": 3.2}; MIN = {"s6": 3.9, "s3": 4.6}
CLICKS = {"s1": [2.0], "s4": [2.1, 4.25], "s5": [1.0, 7.8], "s6": [1.5], "s8": [0.5], "s9": [0.5], "s10": [0.5], "s11": [0.5]}
POPS = {"s2": [0.9, 2.5, 4.1, 6.0, 6.3, 6.6, 8.4], "s3": [0.45], "s4": [0.6, 1.4], "s5": S5T, "s12": [1.0, 2.2, 3.2, 4.5]}
XF = 0.35

def timeline():
    D = json.load(open(f"{HERE}/audio/durations.json")); out = []; t0 = 0.0
    for sid, fn in SCENES:
        lead = LEAD.get(sid, 0.4); dur = max(lead + D[sid] + TAIL.get(sid, 0.7), MIN.get(sid, 0))
        out.append(dict(id=sid, fn=fn, start=t0, dur=dur, lead=lead, voice=D[sid])); t0 += dur
    return out, t0

def render_at(tl, T):
    for i, s in enumerate(tl):
        if T < s["start"] + s["dur"] or i == len(tl) - 1:
            t = T - s["start"]; cv = Cv(); s["fn"](t, cv, s["dur"])
            if i > 0 and t < XF:
                pv = tl[i - 1]; c0 = Cv(); pv["fn"](pv["dur"], c0, pv["dur"])
                return Image.blend(c0.im, cv.im, eo(t / XF))
            return cv.im

# ---------- audio ----------
SR = 44100
def synth_music(total):
    n = int((total + 2) * SR); out = np.zeros(n, np.float32); bpm = 92; beat = 60 / bpm
    chords = [(261.63, 329.63, 392.0), (196.0, 246.94, 293.66), (220.0, 261.63, 329.63), (174.61, 220.0, 261.63)]
    def add(buf, start, sig):
        i = int(start * SR); j = min(n, i + len(sig))
        if i < n: buf[i:j] += sig[: j - i]
    nb = int((total + 2) / (beat * 4)) + 1
    for b in range(nb):
        ch = chords[b % 4]; t0 = b * beat * 4; L = beat * 4 + 0.6
        tt = np.arange(int(L * SR)) / SR
        env = np.minimum(1, tt / 0.6) * np.exp(-np.maximum(0, tt - beat * 4) * 6)
        pad = sum(np.sin(2 * np.pi * f * tt) + 0.5 * np.sin(2 * np.pi * f * 2.003 * tt) for f in ch) * env * 0.05
        add(out, t0, pad.astype(np.float32))
        bt = np.arange(int(1.2 * SR)) / SR
        for k in (0, 2):
            add(out, t0 + k * beat, (np.sin(2 * np.pi * ch[0] / 2 * bt) * np.exp(-bt * 3.2) * 0.22).astype(np.float32))
        arp = [ch[0] * 2, ch[1] * 2, ch[2] * 2, ch[1] * 4, ch[2] * 2, ch[1] * 2, ch[0] * 4, ch[1] * 2]
        pt = np.arange(int(0.6 * SR)) / SR
        for k, f in enumerate(arp):
            sig = (np.sin(2 * np.pi * f * pt) + 0.3 * np.sin(2 * np.pi * 2 * f * pt)) * np.exp(-pt * 7) * 0.09
            add(out, t0 + k * beat / 2, sig.astype(np.float32))
        rng = np.random.default_rng(b)
        for k in range(8):
            ht = np.arange(int(0.05 * SR)) / SR
            add(out, t0 + k * beat / 2 + beat / 4 * (k % 2 == 0) * 0, (rng.standard_normal(len(ht)) * np.exp(-ht * 90) * (0.018 if k % 2 else 0.008)).astype(np.float32))
    out = out[: int((total + 1.5) * SR)]
    out *= np.minimum(1, np.arange(len(out)) / SR / 1.2) * np.minimum(1, (len(out) / SR - np.arange(len(out)) / SR) / 2.5)
    return (out / max(1e-6, np.abs(out).max()) * 0.6).astype(np.float32)

def synth_sfx(tl, total):
    n = int((total + 1) * SR); out = np.zeros(n, np.float32); rng = np.random.default_rng(1)
    t = np.arange(int(0.08 * SR)) / SR
    click = (rng.standard_normal(len(t)) * np.exp(-t * 260) * 0.25 + np.sin(2 * np.pi * 1100 * t) * np.exp(-t * 170) * 0.35).astype(np.float32)
    tp = np.arange(int(0.18 * SR)) / SR
    popf = (np.sin(2 * np.pi * (520 + 700 * tp) * tp) * np.exp(-tp * 22) * 0.16).astype(np.float32)
    for s in tl:
        for key, tab, snd in ((s["id"], CLICKS, click), (s["id"], POPS, popf)):
            for lt in tab.get(key, []):
                i = int((s["start"] + lt) * SR); out[i:i + len(snd)] += snd[: n - i]
    return out

def write_wav(path, x):
    with wave.open(path, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(x, -1, 1) * 32767).astype(np.int16).tobytes())

def srt(tl):
    import re
    def ts(x): h = int(x // 3600); m = int(x % 3600 // 60); s = x % 60; return f"{h:02d}:{m:02d}:{int(s):02d},{int((s % 1) * 1000):03d}"
    txt = dict(SEGMENTS); lines = []; k = 1
    fix = lambda s: s.replace("Volt wise", "Voltwise").replace("Git Hub", "GitHub").replace("P D F", "PDF").replace("d r lahori, slash volt wise", "drlahori/voltwise")
    for s in tl:
        sents = [x for x in re.split(r"(?<=[.?!:])\s+", fix(txt[s["id"]])) if x]
        tot = sum(len(x) for x in sents); a = s["start"] + s["lead"]
        for x in sents:
            d = s["voice"] * len(x) / tot; lines.append(f"{k}\n{ts(a)} --> {ts(a + d)}\n{x}\n"); a += d; k += 1
    open(f"{HERE}/voltwise-intro.srt", "w").write("\n".join(lines))

def main():
    tl, total = timeline()
    if "--still" in sys.argv:
        os.makedirs(f"{HERE}/stills", exist_ok=True)
        for T in [float(x) for x in sys.argv[sys.argv.index("--still") + 1].split(",")]:
            render_at(tl, T).save(f"{HERE}/stills/t{T:06.2f}.png")
        print("total", round(total, 1)); return
    vid = f"{HERE}/_video.mp4"
    p = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-",
                          "-c:v", "libx264", "-preset", "medium", "-crf", "18", "-pix_fmt", "yuv420p", vid], stdin=subprocess.PIPE)
    nf = int(total * FPS)
    for i in range(nf):
        p.stdin.write(render_at(tl, i / FPS).tobytes())
        if i % 150 == 0: print(f"frame {i}/{nf}", flush=True)
    p.stdin.close(); p.wait()
    write_wav(f"{HERE}/_music.wav", synth_music(total)); write_wav(f"{HERE}/_sfx.wav", synth_sfx(tl, total))
    ins = ["-i", f"{HERE}/_music.wav", "-i", f"{HERE}/_sfx.wav"]; fc = []; labs = []
    for k, s in enumerate(tl):
        ins += ["-i", f"{HERE}/audio/{s['id']}.wav"]; ms = int((s["start"] + s["lead"]) * 1000)
        fc.append(f"[{k + 2}:a]aresample={SR},volume=1.5,adelay={ms}|{ms}[v{k}]"); labs.append(f"[v{k}]")
    fc.append("".join(labs) + f"amix=inputs={len(tl)}:normalize=0:duration=longest,asplit=2[vsc][vmix]")
    fc.append("[0:a]volume=0.5[mus]; [mus][vsc]sidechaincompress=threshold=0.02:ratio=9:attack=20:release=600[duck]; [1:a]volume=0.9[sfx]")
    fc.append("[duck][vmix][sfx]amix=inputs=3:normalize=0:duration=longest,loudnorm=I=-16:TP=-1.5[mix]")
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", *ins, "-filter_complex", ";".join(fc), "-map", "[mix]", "-c:a", "aac", "-b:a", "192k", f"{HERE}/_mix.m4a"], check=True)
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", vid, "-i", f"{HERE}/_mix.m4a", "-c:v", "copy", "-c:a", "copy", "-shortest", "-movflags", "+faststart", f"{HERE}/voltwise-intro-animated.mp4"], check=True)
    srt(tl); print("done", round(total, 1), "s")

if __name__ == "__main__":
    main()
