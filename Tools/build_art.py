"""Rebuilds the scenery PNGs and the app icon from the art code. Needs Node and Pillow. Run: python3 Tools/build_art.py"""
import json, pathlib, re, subprocess, tempfile
from PIL import Image
root = pathlib.Path(__file__).resolve().parent.parent
tmp = pathlib.Path(tempfile.mkdtemp())
def load(f):
    w, h = map(int, re.search(r'_(\d+)x(\d+)\.', f.name).groups())
    return Image.frombytes('RGBa', (w, h), f.read_bytes()).convert('RGBA')
subprocess.run(['node', root / 'Tools/scenes.js', tmp], check=True)
out = root / 'Resources/Scenes'; out.mkdir(parents=True, exist_ok=True)
for f in tmp.glob('*.rgba'):
    load(f).convert('RGB').save(out / (f.name.rsplit('_', 1)[0] + '.png'), optimize=True)
js = "const a=require(process.argv[1]),p=a._.pet({th:'day',top:1,face:'cat',up:false,f:.62,t:14});require('fs').writeFileSync(process.argv[2],Buffer.from(p.px))"
pet = tmp / 'icon_120x110.rgba'
subprocess.run(['node', '-e', js, root / 'Resources/art.js', pet], check=True)
icon = Image.open(out / 'widget_day.png').convert('RGBA').crop((90, 34, 154, 98)); p = load(pet)
icon.alpha_composite(p, (0, 0), (28, 34, 92, 98))
cat = root / 'Config/Assets.xcassets'; ico = cat / 'AppIcon.appiconset'; ico.mkdir(parents=True, exist_ok=True)
icon.convert('RGB').resize((1024, 1024), Image.NEAREST).save(ico / 'icon.png', optimize=True)
info = {'info': {'author': 'xcode', 'version': 1}}
(cat / 'Contents.json').write_text(json.dumps(info, indent=2))
(ico / 'Contents.json').write_text(json.dumps({'images': [{'filename': 'icon.png', 'idiom': 'universal', 'platform': 'ios', 'size': '1024x1024'}], **info}, indent=2))
