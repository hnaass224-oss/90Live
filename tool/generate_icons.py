"""Generate 90Live app icons (neon 90 + crown on dark navy)."""
from PIL import Image, ImageDraw, ImageFont
import os

ROOT = os.path.join(os.path.dirname(__file__), '..')

def font(size):
    for path in ('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',
                 '/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf'):
        if os.path.exists(path):
            return ImageFont.truetype(path, size)
    return ImageFont.load_default()

def make(size, path):
    img = Image.new('RGB', (size, size), (3, 6, 18))
    d = ImageDraw.Draw(img)
    # gradient-ish rings
    for i, col in enumerate([(0, 230, 118), (0, 176, 255)]):
        m = int(size * (0.04 + i * 0.035))
        d.rounded_rectangle([m, m, size - m, size - m],
                            radius=int(size * 0.22), outline=col,
                            width=max(2, size // 64))
    # crown
    cx, cy, w, h = size // 2, int(size * 0.30), int(size * 0.34), int(size * 0.16)
    pts = [(cx - w//2, cy + h//2), (cx - w//2, cy - h//4), (cx - w//4, cy + h//8),
           (cx, cy - h//2), (cx + w//4, cy + h//8), (cx + w//2, cy - h//4),
           (cx + w//2, cy + h//2)]
    d.polygon(pts, fill=(255, 193, 7))
    # 90
    f = font(int(size * 0.42))
    d.text((cx, int(size * 0.62)), '90', font=f, fill=(0, 230, 118),
           anchor='mm')
    f2 = font(int(size * 0.13))
    d.text((cx, int(size * 0.86)), 'LIVE', font=f2, fill=(0, 176, 255),
           anchor='mm')
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path)
    print(path, size)

for name, size in [('mdpi', 48), ('hdpi', 72), ('xhdpi', 96),
                   ('xxhdpi', 144), ('xxxhdpi', 192)]:
    make(size, os.path.join(ROOT, f'android/app/src/main/res/mipmap-{name}/ic_launcher.png'))
make(192, os.path.join(ROOT, 'web/icons/Icon-192.png'))
make(512, os.path.join(ROOT, 'web/icons/Icon-512.png'))
make(192, os.path.join(ROOT, 'web/icons/Icon-maskable-192.png'))
make(512, os.path.join(ROOT, 'web/icons/Icon-maskable-512.png'))
make(64, os.path.join(ROOT, 'web/favicon.png'))
make(1024, os.path.join(ROOT, 'assets/icon-1024.png'))
