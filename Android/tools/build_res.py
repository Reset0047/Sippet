"""Draws the app icon and the previews in the widget list from the art code. Needs Node and Pillow. Run: python3 Android/tools/build_res.py"""
import pathlib, subprocess
from PIL import Image, ImageDraw
root = pathlib.Path(__file__).resolve().parents[2]
scenes, out = root / 'Resources/Scenes', root / 'Android/app/src/main/res/drawable-nodpi'
out.mkdir(parents=True, exist_ok=True)
JS = '''const a = require(process.argv[1]), n = process.argv[2];
const s = { th: 'day', ml: 1500, goal: 2000, cup: 300, hour: 14, since: 20, fx: '', streak: 3, week: [1.2, .75, 1.05, .3, .75, 1.05, .75].map((f, i) => ({ f, l: 'TFSSMTW'[i] })) };
const c = n === 'icon' ? a._.pet({ th: 'day', top: 1, face: 'cat', up: false, f: .62, t: 14 }) : a[n](s);
process.stdout.write(Buffer.concat([Buffer.from(Uint32Array.of(c.w, c.h).buffer), Buffer.from(c.px)]));'''
def art(name):
    raw = subprocess.run(['node', '-e', JS, root / 'Resources/art.js', name], check=True, capture_output=True).stdout
    size = tuple(int.from_bytes(raw[i:i + 4], 'little') for i in (0, 4))
    return Image.frombytes('RGBa', size, raw[8:]).convert('RGBA')
for name, picture in (('small', 'small'), ('medium', 'medium'), ('large', 'widget')):
    whole = Image.open(scenes / f'{picture}_day.png').convert('RGBA')
    whole.alpha_composite(art(picture))
    whole = whole.resize((whole.width * 4, whole.height * 4), Image.NEAREST)
    round_ = Image.new('L', whole.size, 0)
    ImageDraw.Draw(round_).rounded_rectangle((0, 0, whole.width - 1, whole.height - 1), 44, fill=255)
    whole.putalpha(round_)
    whole.save(out / f'preview_{name}.png', optimize=True)
# Phones show only the middle two thirds of an icon layer. Here a layer is 120 art pixels, so 80 of them are visible.
Image.open(scenes / 'widget_day.png').convert('RGB').crop((49, 5, 169, 125)).resize((480, 480), Image.NEAREST).save(out / 'icon_back.png', optimize=True)
front = Image.new('RGBA', (120, 120))
front.alpha_composite(art('icon').crop((24, 30, 96, 106)), (24, 21))
front.resize((480, 480), Image.NEAREST).save(out / 'icon_front.png', optimize=True)
