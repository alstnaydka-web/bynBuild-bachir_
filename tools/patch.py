import re, math
from PIL import Image, ImageDraw

M = 'android/app/src/main/AndroidManifest.xml'
s = open(M, encoding='utf-8').read()
if 'ACCESS_FINE_LOCATION' not in s:
    perms = ''.join(
        '    <uses-permission android:name="android.permission.%s"/>\n' % p
        for p in ['INTERNET', 'VIBRATE', 'ACCESS_COARSE_LOCATION', 'ACCESS_FINE_LOCATION'])
    q = ('    <queries>\n        <intent>\n'
         '            <action android:name="android.intent.action.VIEW"/>\n'
         '            <data android:scheme="https"/>\n        </intent>\n    </queries>\n')
    s = s.replace('<application', perms + q + '    <application', 1)
s = re.sub(r'android:label="[^"]*"', 'android:label="رفيق أحمد"', s, count=1)
open(M, 'w', encoding='utf-8').write(s)

N = 512
img = Image.new('RGB', (N, N))
d = ImageDraw.Draw(img)
for y in range(N):
    t = y / N
    d.line([(0, y), (N, y)], fill=(int(8 + 10 * t), int(95 - 30 * t), int(85 - 25 * t)))
gold = Image.new('RGB', (N, N), (232, 190, 70))
mask = Image.new('L', (N, N), 0)
md = ImageDraw.Draw(mask)
md.ellipse([96, 106, 396, 406], fill=255)
md.ellipse([166, 76, 436, 346], fill=0)
img.paste(gold, (0, 0), mask)
cx, cy, R, r = 356, 232, 44, 18
pts = []
for i in range(10):
    a = -math.pi / 2 + i * math.pi / 5
    rad = R if i % 2 == 0 else r
    pts.append((cx + rad * math.cos(a), cy + rad * math.sin(a)))
d.polygon(pts, fill=(232, 190, 70))
for folder, size in [('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)]:
    img.resize((size, size), Image.LANCZOS).save('android/app/src/main/res/mipmap-%s/ic_launcher.png' % folder)
print('patched')
