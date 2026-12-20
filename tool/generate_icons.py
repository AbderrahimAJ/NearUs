"""Generate NearUs launcher icon sources (run: python3 tool/generate_icons.py).

Geometry must match NearUsMarkPainter in lib/core/widgets/nearus_mark.dart.
"""
from PIL import Image, ImageDraw

BG = (11, 15, 26, 255)
CORAL = (255, 106, 77, 255)
TEAL = (31, 181, 163, 255)
ARC = (238, 241, 248, 110)
SS = 4  # supersampling


def bezier(a, c, b, n=1200):
    pts = []
    for i in range(n + 1):
        t = i / n
        x = (1 - t) ** 2 * a[0] + 2 * (1 - t) * t * c[0] + t ** 2 * b[0]
        y = (1 - t) ** 2 * a[1] + 2 * (1 - t) * t * c[1] + t ** 2 * b[1]
        pts.append((x, y))
    return pts


def render(size, scale, background):
    s = size * SS
    img = Image.new("RGBA", (s, s), background)
    d = ImageDraw.Draw(img)
    off = (1 - scale) / 2

    def p(pt):
        return ((off + pt[0] * scale) * s, (off + pt[1] * scale) * s)

    a, b, c = (0.27, 0.58), (0.73, 0.58), (0.5, 0.12)
    pts = [p(q) for q in bezier(a, c, b)]
    w = 0.035 * scale * s
    layer = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    ld = ImageDraw.Draw(layer)
    for q in pts:  # stamp round dots along the path for clean edges
        ld.ellipse((q[0] - w / 2, q[1] - w / 2, q[0] + w / 2, q[1] + w / 2), fill=ARC)
    r = 0.085 * scale * s
    for q, col in ((a, CORAL), (b, TEAL)):
        cx, cy = p(q)
        ld.ellipse((cx - r, cy - r, cx + r, cy + r), fill=col)
        ld.ellipse((cx - w / 2, cy - w / 2, cx + w / 2, cy + w / 2), fill=col)
    img = Image.alpha_composite(img, layer)
    return img.resize((size, size), Image.LANCZOS)


render(1024, 0.8, BG).save("assets/icon/nearus_icon.png")
# Adaptive foreground: content kept inside the 66% safe zone.
render(1024, 0.62, (0, 0, 0, 0)).save("assets/icon/nearus_icon_foreground.png")
print("ok")
