# Builds a ~45 s captioned intro video for Voltwise from docs/images (no voice-over).
import subprocess, os
from PIL import Image, ImageDraw, ImageFont
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
IMG = os.path.join(R, "docs/images"); OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "frames")
os.makedirs(OUT, exist_ok=True)
W, H = 1920, 1080
F = "/usr/share/fonts/opentype/inter/InterDisplay-Bold.otf"
FR = "/usr/share/fonts/opentype/inter/Inter-Regular.otf"
def font(p, s): return ImageFont.truetype(p, s)
def bg():
    im = Image.new("RGB", (W, H)); d = ImageDraw.Draw(im)
    for y in range(H):
        t = y / H; d.line([(0, y), (W, y)], fill=(int(14+10*t), int(24+20*t), int(48+40*t)))
    return im
def shot(name, h, crop=None):
    s = Image.open(os.path.join(IMG, name)).convert("RGBA")
    if crop: s = s.crop(crop)
    w = int(s.width * h / s.height); s = s.resize((w, h), Image.LANCZOS)
    m = Image.new("L", s.size, 0); ImageDraw.Draw(m).rounded_rectangle([0, 0, *s.size], 24, fill=255)
    sh = Image.new("RGBA", (s.width+80, s.height+80), (0,0,0,0))
    ImageDraw.Draw(sh).rounded_rectangle([40, 56, s.width+40, s.height+56], 24, fill=(0,0,0,120))
    from PIL import ImageFilter
    return s, m, sh.filter(ImageFilter.GaussianBlur(24))
def wrap(d, text, f, maxw):
    lines, cur = [], ""
    for w in text.split():
        t = (cur+" "+w).strip()
        if d.textlength(t, font=f) <= maxw: cur = t
        else: lines.append(cur); cur = w
    return lines + [cur]
scenes = [
 ("icon", "Voltwise", "Your Mac's battery, at a glance.", None),
 ("menubar-states.png", "Always in your menu bar", "Pick your icon style. Colours show the level, a leaf shows Low Power Mode.", (0,0,1920,810)),
 ("panel.png", "One click, everything you need", "Time left, battery health, power use, and the 3 apps using the most power. Switch Low Power Mode right there.", None),
 ("dashboard-history.png", "See how your battery behaves", "Charts for 24 hours, 7 days or 30 days, plus how long a charge really lasts you.", None),
 ("dashboard-sessions.png", "Every unplug and charge, logged", "How long, how fast it drained, how much energy. Export to CSV.", None),
 ("dashboard-health.png", "Know your battery's health", "Capacity, cycle count, temperature and charger at a glance.", None),
 ("dashboard-battery-check.png", "Battery Check", "A quick verdict, a capacity test, and a PDF report you can save or share.", None),
 ("dashboard-settings.png", "Smart alerts", "Low battery, unplug reminders, fully charged, running hot, and updates.", None),
 ("end", "Free and open source", "github.com/drlahori/voltwise", None),
]
for i, (img, title, sub, crop) in enumerate(scenes):
    im = bg(); d = ImageDraw.Draw(im)
    if img in ("icon", "end"):
        ic = Image.open(os.path.join(IMG, "icon.png")).convert("RGBA").resize((300, 300), Image.LANCZOS)
        im.paste(ic, ((W-300)//2, 220), ic)
        ft, fs = font(F, 120), font(FR, 52)
        d.text((W/2, 620), title, font=ft, fill="white", anchor="mm")
        d.text((W/2, 740), sub, font=fs, fill=(170,200,255), anchor="mm")
        if img == "end": d.text((W/2, 860), "macOS 13 or later · MIT licence", font=font(FR,36), fill=(130,150,190), anchor="mm")
    else:
        s, m, sh = shot(img, 880 if "panel" in img else (600 if crop else 700), crop)
        x = W - s.width - 120; y = (H - s.height)//2
        if crop: x = (W - s.width)//2; y = 400
        im.paste(sh, (x-40, y-40), sh); im.paste(s, (x, y), m)
        tw = 720 if not crop else 1500
        tx, ty = (110, 300) if not crop else (210, 110)
        if x < tx + tw and not crop: tw = x - tx - 60
        d.rounded_rectangle([tx, ty-30, tx+130, ty-22], 4, fill=(255,205,60))
        ty2 = ty
        for ln in wrap(d, title, font(F, 68), tw):
            d.text((tx, ty2), ln, font=font(F, 68), fill="white"); ty2 += 84
        y2 = ty2 + 20
        for ln in wrap(d, sub, font(FR, 40), tw):
            d.text((tx, y2), ln, font=font(FR, 40), fill=(190,210,245)); y2 += 58
    im.save(f"{OUT}/s{i}.png")
n = len(scenes); D = 5.0; X = 0.8
ins = []; 
for i in range(n): ins += ["-loop","1","-t",str(D+X),"-i",f"{OUT}/s{i}.png"]
f = ""; last = "[0:v]"
for i in range(1, n):
    f += f"{last}[{i}:v]xfade=transition=fade:duration={X}:offset={i*(D):.2f}[v{i}];"; last = f"[v{i}]"
total = n*D + X
f += f"{last}format=yuv420p[out]"
subprocess.run(["ffmpeg","-y",*ins,"-filter_complex",f,"-map","[out]","-r","30","-c:v","libx264","-crf","18",
  "-t",str(total),"-movflags","+faststart",os.path.join(os.path.dirname(OUT),"voltwise-intro.mp4")],check=True)
