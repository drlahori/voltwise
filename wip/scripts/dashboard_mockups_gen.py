"""Generates static HTML mockups of each Voltwise dashboard tab (for the README)."""
import math, os, random, sys

OUT = sys.argv[1]
os.makedirs(OUT, exist_ok=True)

GREEN, ORANGE, RED, YEL, BLUE = '#32d74b', '#ff9f0a', '#ff453a', '#ffd60a', '#0a84ff'
SUB = '#a1a1a6'
TABS = [('History', 'chart'), ('Sessions', 'list'), ('Health', 'heart'), ('Battery Check', 'seal'), ('Settings', 'gear')]

ICONS = {
    'chart': '<path d="M3 3v18h18"/><path d="M7 15l4-4 3 3 5-6"/>',
    'list': '<path d="M8 6h13M8 12h13M8 18h13"/><circle cx="4" cy="6" r="1"/><circle cx="4" cy="12" r="1"/><circle cx="4" cy="18" r="1"/>',
    'heart': '<path d="M19 14c1.5-1.5 3-3.2 3-5.5A5.5 5.5 0 0 0 16.5 3c-1.8 0-3 .5-4.5 2-1.5-1.5-2.7-2-4.5-2A5.5 5.5 0 0 0 2 8.5c0 2.3 1.5 4 3 5.5l7 7Z"/>',
    'seal': '<path d="M12 2l2.4 2.1 3.2-.3.9 3.1 2.8 1.6-1.2 3 1.2 3-2.8 1.6-.9 3.1-3.2-.3L12 22l-2.4-2.1-3.2.3-.9-3.1-2.8-1.6 1.2-3-1.2-3 2.8-1.6.9-3.1 3.2.3Z"/><path d="M8.5 12l2.5 2.5 4.5-5"/>',
    'gear': '<circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.7 1.7 0 0 0 .3 1.8l.1.1a2 2 0 1 1-2.8 2.8l-.1-.1a1.7 1.7 0 0 0-1.8-.3 1.7 1.7 0 0 0-1 1.5V21a2 2 0 1 1-4 0v-.1a1.7 1.7 0 0 0-1.1-1.5 1.7 1.7 0 0 0-1.8.3l-.1.1a2 2 0 1 1-2.8-2.8l.1-.1a1.7 1.7 0 0 0 .3-1.8 1.7 1.7 0 0 0-1.5-1H3a2 2 0 1 1 0-4h.1a1.7 1.7 0 0 0 1.5-1.1 1.7 1.7 0 0 0-.3-1.8l-.1-.1a2 2 0 1 1 2.8-2.8l.1.1a1.7 1.7 0 0 0 1.8.3H9a1.7 1.7 0 0 0 1-1.5V3a2 2 0 1 1 4 0v.1a1.7 1.7 0 0 0 1 1.5 1.7 1.7 0 0 0 1.8-.3l.1-.1a2 2 0 1 1 2.8 2.8l-.1.1a1.7 1.7 0 0 0-.3 1.8V9a1.7 1.7 0 0 0 1.5 1H21a2 2 0 1 1 0 4h-.1a1.7 1.7 0 0 0-1.5 1Z"/>',
}

def icon(name, size=15, color='currentColor'):
    return (f'<svg width="{size}" height="{size}" viewBox="0 0 24 24" fill="none" stroke="{color}" '
            f'stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">{ICONS[name]}</svg>')

def segments(items, selected, small=False):
    fs = 13
    out = []
    for title, ic in items:
        on = title == selected
        bg = 'background: rgba(255,255,255,0.14);' if on else ''
        col = '#fff' if on else SUB
        w = 600 if on else 400
        i = icon(ic) if ic else ''
        out.append(f'<span style="display: inline-flex; align-items: center; gap: 6px; padding: 6px 12px; border-radius: 999px; {bg} color: {col}; font-size: {fs}px; font-weight: {w}">{i}{title}</span>')
    return f'<div style="display: inline-flex; gap: 2px; padding: 3px; border-radius: 999px; background: rgba(255,255,255,0.06)">{"".join(out)}</div>'

def window(tab, body):
    return f'''<!doctype html><html><head><meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
<style>body{{margin:0;background:transparent;font-family:-apple-system,BlinkMacSystemFont,Inter,sans-serif;color:#fff}}</style></head><body>
<div id="win" style="width: 780px; height: 588px; margin: 24px; border-radius: 12px; overflow: hidden; background: #1e1e1e; box-shadow: 0 20px 50px rgba(0,0,0,0.45), 0 0 0 1px rgba(255,255,255,0.1); display: flex; flex-direction: column">
<div style="height: 28px; display: flex; align-items: center; gap: 8px; padding: 0 12px; position: relative">
<span style="width: 12px; height: 12px; border-radius: 50%; background: #ff5f57"></span>
<span style="width: 12px; height: 12px; border-radius: 50%; background: #febc2e"></span>
<span style="width: 12px; height: 12px; border-radius: 50%; background: #4a4a4a"></span>
<span style="position: absolute; left: 0; right: 0; text-align: center; font-size: 13px; font-weight: 600; color: {SUB}">Voltwise</span>
</div>
<div style="flex: 1; padding: 10px 20px 20px; display: flex; flex-direction: column; gap: 16px; min-height: 0">
<div style="display: flex; justify-content: center">{segments(TABS, tab)}</div>
<div style="flex: 1; min-height: 0; display: flex; flex-direction: column; gap: 16px">{body}</div>
</div></div></body></html>'''

def summary(t, v):
    return f'<div style="display: flex; flex-direction: column; gap: 2px"><span style="font-size: 11px; color: {SUB}">{t}</span><span style="font-size: 17px; font-weight: 600">{v}</span></div>'

# ---------- History ----------
def history():
    random.seed(4)
    pts = []  # (hour 0..24, percent, plugged)
    level, t = 100.0, 0.0
    plan = [(0, 7, False, -0.0), ]
    # morning on battery, midday charge, afternoon battery, evening charge
    segs = [(0, 1.0, True), (1.0, 4.5, False), (4.5, 5.6, True), (5.6, 10.5, False), (10.5, 12.0, True), (12.0, 17.5, False), (17.5, 18.6, True), (18.6, 24, False)]
    for a, b, plug in segs:
        t = a
        while t < b:
            rate = 38 if plug else -random.uniform(7, 12)
            level = max(8, min(100, level + rate * 0.25))
            pts.append((t, level, plug))
            t += 0.25
    W, H, L, T = 700, 250, 34, 10
    def x(h): return L + (W - L - 10) * h / 24
    def y(p): return T + (H - T - 24) * (1 - p / 100)
    line = ' '.join(f'{x(h):.1f},{y(p):.1f}' for h, p, _ in pts)
    dots = ''.join(f'<circle cx="{x(h):.1f}" cy="{y(p):.1f}" r="2.6" fill="{GREEN if pl else ORANGE}"/>' for h, p, pl in pts[::2])
    grid = ''.join(f'<line x1="{L}" x2="{W-10}" y1="{y(v):.1f}" y2="{y(v):.1f}" stroke="rgba(255,255,255,0.1)"/><text x="{L-8}" y="{y(v)+4:.1f}" font-size="10" fill="{SUB}" text-anchor="end">{v}</text>' for v in (0, 25, 50, 75, 100))
    labels = ''.join(f'<text x="{x(h):.1f}" y="{H-4}" font-size="10" fill="{SUB}" text-anchor="{'start' if h == 0 else 'end' if h == 24 else 'middle'}">{lab}</text>' for h, lab in ((0, '12 AM'), (6, '6 AM'), (12, '12 PM'), (18, '6 PM'), (24, '12 AM')))
    chart = (f'<svg width="{W}" height="{H}" viewBox="0 0 {W} {H}" role="img" aria-label="Battery level over 24 hours">{grid}{labels}'
             f'<polyline points="{line}" fill="none" stroke="rgba(255,255,255,0.35)" stroke-width="1.5"/>{dots}</svg>')
    legend = (f'<div style="display: flex; gap: 16px; font-size: 12px; color: {SUB}">'
              f'<span style="display: inline-flex; align-items: center; gap: 6px"><span style="width: 8px; height: 8px; border-radius: 50%; background: {ORANGE}"></span>On battery</span>'
              f'<span style="display: inline-flex; align-items: center; gap: 6px"><span style="width: 8px; height: 8px; border-radius: 50%; background: {GREEN}"></span>Plugged in</span></div>')
    body = (f'<div>{segments([("24 hours", None), ("7 days", None), ("30 days", None)], "24 hours")}</div>'
            f'<div style="display: flex; gap: 28px">{summary("Typical drain", "9.6%/h")}{summary("Full charge lasts", "10h 25m")}{summary("Avg. time unplugged", "4h 40m")}{summary("Longest unplugged", "5h 30m")}{summary("Charges", "4")}</div>'
            f'{legend}{chart}')
    return window('History', body)

# ---------- Sessions ----------
def sessions():
    rows = [
        (False, 'On battery 1h 05m', 'Today, 5:40 PM', '64% → 53%', '−10.2%/h', '7.1 Wh', True),
        (True, 'Charged 1h 06m', 'Today, 4:34 PM', '22% → 64%', '+38.2%/h', '29.4 Wh', False),
        (False, 'On battery 5h 30m', 'Today, 11:04 AM', '78% → 22%', '−10.2%/h', '39.0 Wh', False),
        (True, 'Charged 1h 30m', 'Today, 9:34 AM', '41% → 78%', '+24.7%/h', '26.0 Wh', False),
        (False, 'On battery 3h 30m', 'Today, 6:04 AM', '79% → 41%', '−10.9%/h', '26.6 Wh', False),
        (True, 'Charged 1h 00m', 'Today, 5:04 AM', '45% → 79%', '+34.0%/h', '23.8 Wh', False),
        (False, 'On battery 4h 10m', 'Yesterday, 9:20 PM', '88% → 45%', '−10.3%/h', '30.2 Wh', False),
    ]
    items = []
    for plug, title, date, change, rate, wh, now in rows:
        ic = (f'<svg width="18" height="18" viewBox="0 0 24 24" fill="{GREEN}" aria-hidden="true"><path d="M13 2 4 14h7l-1 8 9-12h-7z"/></svg>' if plug else
              f'<svg width="22" height="14" viewBox="0 0 27 13" aria-hidden="true"><rect x="0.6" y="0.6" width="23" height="11.8" rx="3.4" fill="none" stroke="{ORANGE}" stroke-width="1.2"/><rect x="2.4" y="2.4" width="10" height="8.2" rx="1.8" fill="{ORANGE}"/><rect x="24.6" y="4.5" width="1.8" height="4" rx="0.9" fill="{ORANGE}"/></svg>')
        badge = f'<span style="font-size: 11px; font-weight: 700; color: {BLUE}; margin-left: 8px">Now</span>' if now else ''
        items.append(
            f'<div style="display: flex; align-items: center; gap: 12px; padding: 10px 4px; border-bottom: 1px solid rgba(255,255,255,0.08)">'
            f'<span style="width: 24px; display: flex; justify-content: center">{ic}</span>'
            f'<div style="flex: 1; display: flex; flex-direction: column; gap: 2px"><span style="font-size: 14px">{title}{badge}</span><span style="font-size: 12px; color: {SUB}">{date}</span></div>'
            f'<span style="width: 80px; text-align: right; font-size: 13px; color: {SUB}">{wh}</span>'
            f'<div style="width: 110px; display: flex; flex-direction: column; align-items: flex-end; gap: 2px"><span style="font-size: 14px; font-variant-numeric: tabular-nums">{change}</span><span style="font-size: 12px; color: {SUB}">{rate}</span></div></div>')
    head = (f'<div style="display: flex; align-items: center; justify-content: space-between">'
            f'{segments([("All", None), ("On battery", None), ("Charging", None)], "All")}'
            f'<span style="font-size: 13px; padding: 5px 12px; border-radius: 6px; background: rgba(255,255,255,0.12)">Export CSV…</span></div>')
    return window('Sessions', head + f'<div style="display: flex; flex-direction: column; overflow: hidden">{"".join(items)}</div>')

# ---------- Health ----------
def health():
    def tile(t, v, n):
        return (f'<div style="flex: 1; padding: 14px; border-radius: 10px; background: rgba(255,255,255,0.05); display: flex; flex-direction: column; gap: 4px">'
                f'<span style="font-size: 11px; color: {SUB}">{t}</span><span style="font-size: 17px; font-weight: 600">{v}</span><span style="font-size: 11px; color: {SUB}">{n}</span></div>')
    card = (f'<div style="display: flex; align-items: center; gap: 24px; padding: 18px; border-radius: 12px; background: rgba(255,255,255,0.05)">'
            f'<div style="width: 150px; display: flex; flex-direction: column; gap: 2px"><span style="font-size: 11px; color: {SUB}">Health</span>'
            f'<span style="font-size: 40px; font-weight: 600">93.0%</span><span style="font-size: 13px; font-weight: 500; color: {GREEN}">Good</span></div>'
            f'<div style="flex: 1; display: flex; flex-direction: column; gap: 8px"><span style="font-size: 13px">Your battery is in great shape.</span>'
            f'<div style="height: 10px; border-radius: 999px; background: rgba(255,255,255,0.1)"><div style="width: 93%; height: 100%; border-radius: 999px; background: {GREEN}"></div></div>'
            f'<div style="display: flex; justify-content: space-between; font-size: 11px; color: {SUB}"><span>Now: 8089 mAh</span><span>When new: 8694 mAh</span></div></div></div>')
    tiles = f'<div style="display: flex; gap: 12px">{tile("Charge cycles", "116", "116 of ~1000 rated")}{tile("Temperature", "30.4°C", "Normal")}{tile("Voltage", "11.41 V", "&nbsp;")}{tile("Charger", "Not connected", "&nbsp;")}</div>'
    # a few weeks of daily health readings (example)
    vals = [94.6, 94.5, 94.4, 94.4, 94.2, 94.1, 94.0, 93.9, 93.8, 93.8, 93.6, 93.5, 93.4, 93.3, 93.2, 93.1, 93.0]
    W, H = 730, 150
    def x(i): return 40 + (W - 60) * i / (len(vals) - 1)
    def y(v): return 12 + (H - 36) * (95 - v) / 3
    line = ' '.join(f'{x(i):.1f},{y(v):.1f}' for i, v in enumerate(vals))
    dots = ''.join(f'<circle cx="{x(i):.1f}" cy="{y(v):.1f}" r="3" fill="{BLUE}"/>' for i, v in enumerate(vals))
    grid = ''.join(f'<line x1="40" x2="{W-20}" y1="{y(v):.1f}" y2="{y(v):.1f}" stroke="rgba(255,255,255,0.1)"/><text x="32" y="{y(v)+4:.1f}" font-size="10" fill="{SUB}" text-anchor="end">{v}%</text>' for v in (92, 93, 94, 95))
    chart = f'<svg width="{W}" height="{H}" viewBox="0 0 {W} {H}" role="img" aria-label="Health over time">{grid}<polyline points="{line}" fill="none" stroke="{BLUE}" stroke-width="2"/>{dots}</svg>'
    return window('Health', card + tiles + '<span style="font-size: 15px; font-weight: 600">Health over time</span>' + chart)

# ---------- Battery Check ----------
def check():
    def item(label, hint, value, ok):
        mark = (f'<svg width="18" height="18" viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="10" fill="{GREEN}"/><path d="M7.5 12.5l3 3 6-6.5" fill="none" stroke="#1e1e1e" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/></svg>'
                if ok else f'<span style="width: 18px; height: 18px; border-radius: 50%; border: 1.5px solid {SUB}; box-sizing: border-box"></span>')
        return (f'<div style="display: flex; align-items: center; gap: 10px; padding: 9px 0; border-bottom: 1px solid rgba(255,255,255,0.08)">{mark}'
                f'<div style="flex: 1; display: flex; flex-direction: column; gap: 1px"><span style="font-size: 13px">{label}</span><span style="font-size: 11px; color: {SUB}">{hint}</span></div>'
                f'<span style="font-size: 13px; font-weight: 600">{value}</span></div>')
    items = (item('Charge cycles', 'New batteries have fewer than 10. Mac batteries are rated for 1000.', '116', True)
             + item('Health', 'Capacity compared to when new', '93.0%', True)
             + item('Condition', 'As reported by macOS', 'Normal', True)
             + item('Temperature', 'Under 40°C is healthy', '30.4°C', True)
             + item('Charging', 'Plug in the charger to check', '–', False))
    def bar(t, v, f, c):
        return (f'<div style="display: flex; flex-direction: column; gap: 4px"><div style="display: flex; justify-content: space-between; font-size: 12px"><span style="color: {SUB}">{t}</span><span style="font-weight: 600">{v}</span></div>'
                f'<div style="height: 6px; border-radius: 999px; background: rgba(255,255,255,0.1)"><div style="width: {f}%; height: 100%; border-radius: 999px; background: {c}"></div></div></div>')
    verdict = (f'<div style="display: flex; gap: 16px; align-items: flex-start">'
               f'<svg width="44" height="44" viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="10" fill="{GREEN}"/><path d="M7.5 12.5l3 3 6-6.5" fill="none" stroke="#1e1e1e" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/></svg>'
               f'<div style="display: flex; flex-direction: column; gap: 3px"><span style="font-size: 11px; font-weight: 700; color: {GREEN}">VERDICT</span><span style="font-size: 26px; font-weight: 700">Good</span>'
               f'<span style="font-size: 13px; color: {SUB}">This battery has normal wear and still holds most of its original charge.</span></div></div>')
    cols = (f'<div style="display: flex; gap: 28px"><div style="flex: 1">{items}</div>'
            f'<div style="width: 260px; display: flex; flex-direction: column; gap: 10px"><span style="font-size: 15px; font-weight: 600">Capacity</span>'
            f'{bar("Holds now", "8089 mAh", 93, GREEN)}{bar("Rated (when new)", "8694 mAh", 100, "#8e8e93")}'
            f'<span style="font-size: 20px; font-weight: 700; color: {GREEN}">93.0% health</span></div></div>')
    btn = f'<div style="display: flex; justify-content: flex-end"><span style="font-size: 13px; font-weight: 500; padding: 6px 14px; border-radius: 6px; background: {BLUE}">Run full capacity test</span></div>'
    return window('Battery Check', f'<div>{segments([("Quick check", None), ("Capacity test", None), ("Report", None)], "Quick check")}</div>' + verdict + cols + btn)

# ---------- Settings ----------
def settings():
    def row(label, ctrl, sub=None):
        s = f'<span style="font-size: 11px; color: {SUB}">{sub}</span>' if sub else ''
        return (f'<div style="display: flex; align-items: center; gap: 12px; padding: 9px 14px; border-bottom: 1px solid rgba(255,255,255,0.07)">'
                f'<div style="flex: 1; display: flex; flex-direction: column; gap: 2px"><span style="font-size: 13px">{label}</span>{s}</div>{ctrl}</div>')
    def sw(on=True):
        return (f'<span style="width: 32px; height: 18px; border-radius: 999px; background: {BLUE if on else "rgba(255,255,255,0.2)"}; position: relative; display: inline-block">'
                f'<span style="position: absolute; top: 2px; {"right" if on else "left"}: 2px; width: 14px; height: 14px; border-radius: 50%; background: #fff"></span></span>')
    def section(title, rows):
        return (f'<div style="display: flex; flex-direction: column; gap: 6px"><span style="font-size: 12px; font-weight: 600; color: {SUB}; padding-left: 4px">{title}</span>'
                f'<div style="border-radius: 10px; background: rgba(255,255,255,0.05); overflow: hidden">{"".join(rows)}</div></div>')
    gauge = ('<svg width="16" height="16" viewBox="0 0 16 16" aria-hidden="true"><circle cx="8" cy="8" r="6" fill="none" stroke="rgba(255,255,255,0.28)" stroke-width="3.2" stroke-linecap="round" stroke-dasharray="28.3 37.7" transform="rotate(135 8 8)"/>'
             f'<circle cx="8" cy="8" r="6" fill="none" stroke="{YEL}" stroke-width="3.2" stroke-linecap="round" stroke-dasharray="13.3 37.7" transform="rotate(135 8 8)"/></svg>')
    picker = f'<span style="display: inline-flex; align-items: center; gap: 6px; font-size: 13px; padding: 3px 10px; border-radius: 6px; background: rgba(255,255,255,0.1)">{gauge} Voltwise gauge ⌄</span>'
    dot = lambda c: f'<span style="width: 10px; height: 10px; border-radius: 50%; background: {c}; display: inline-block"></span>'
    legend = (f'<div style="display: flex; gap: 18px; padding: 9px 14px; border-bottom: 1px solid rgba(255,255,255,0.07); font-size: 12px; color: {SUB}">'
              f'<span style="display: inline-flex; gap: 6px; align-items: center">{dot(GREEN)} 50%+ or charging</span>'
              f'<span style="display: inline-flex; gap: 6px; align-items: center">{dot(YEL)} Below 50%</span>'
              f'<span style="display: inline-flex; gap: 6px; align-items: center">{dot(RED)} At your low level (20%)</span></div>')
    left = (section('Menu bar', [row('Icon style', picker), row('Colour icon by battery level', sw(), "The icon's colour shows how much charge is left at a glance."), legend,
                                 row('Show percentage', sw()), row('Launch at login', sw())])
            + section('Updates', [row('Voltwise is up to date.', '<span style="font-size: 13px; padding: 3px 10px; border-radius: 6px; background: rgba(255,255,255,0.1)">Check now</span>')]))
    right = (section('Notifications', [row('Allow Voltwise notifications', sw(), 'Turn off to silence all of them.')])
             + section('Notify me when…', [row('Low battery', sw()), row('Remind me to unplug (at 80%)', sw()), row('Fully charged', sw(False)),
                                           row('Battery too hot', sw()), row('Unusual drain while asleep', sw()), row('Low Power Mode turns on or off', sw()),
                                           row('A Voltwise update is ready', sw())]))
    return window('Settings', f'<div style="display: flex; gap: 16px"><div style="flex: 1; display: flex; flex-direction: column; gap: 14px">{left}</div>'
                              f'<div style="flex: 1; display: flex; flex-direction: column; gap: 14px">{right}</div></div>')

for name, fn in [('history', history), ('sessions', sessions), ('health', health), ('battery-check', check), ('settings', settings)]:
    open(os.path.join(OUT, f'{name}.html'), 'w').write(fn())
print('ok')
