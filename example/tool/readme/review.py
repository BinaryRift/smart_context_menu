"""Build a local gallery of the README recordings."""

import argparse
from pathlib import Path
import subprocess as sp
from html import escape

from capture import MEDIA, video_directory

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--out', type=Path, metavar='DIR', help='override the release video directory')
root = video_directory(parser, parser.parse_args().out).resolve()
page_title = 'Smart Context Menu · README'
if MEDIA in root.parents:
    page_title += ' ' + escape(root.relative_to(MEDIA).parts[0])
(root / 'preview').mkdir(parents=True, exist_ok=True)

scenes = [
    ('Contract.pdf', 'Выбор действия в ряду и списке', 3.64),
    ('Hiking club', 'Меню сообщения над озером', 3.48),
    ('Saturday hike', 'Раскрытие реакций и прокрутка сообщения в обе стороны', 5.55),
    ('Drawing toolbar', 'Pen, Shapes и возврат к инструментам', 4.65),
    ('Editing rows', 'Курсив и выравнивание по центру', 4.3),
    ('Message activity', 'Реакции, время просмотров и вторая страница', 5.85),
    ('Liquid stretch', 'Жест с выходом за край меню', 5.85),
    ('Backup.zip', 'Подъём строки, Share и возврат', 3.9),
    ('Notes.txt', 'Отмена и завершение свайпа вправо', 7.72),
    ('Pinned header', 'Полосы под панелью реакций', 4.9),
    ('Hero', 'Двойной тап рядом с озером и открытие фото из превью', 3.1),
    ('Reactions', 'Время реакций и загрузка второй страницы', 5.2),
]
cards = {}
for i,(title, desc, at) in enumerate(scenes,1):
    key = f'V{i}'
    source = root / f'{key}.mp4'
    if not source.exists():
        source = root / f'{key}.mov'
    if not source.exists():
        continue
    preview = root / 'preview' / f'{key}.mp4'
    cover = preview.with_suffix('.jpg')
    print(source.name, flush=True)
    if not preview.exists() or not preview.stat().st_size or preview.stat().st_mtime < source.stat().st_mtime:
        sp.run(['ffmpeg','-xerror','-v','error','-y','-i',source,'-map','0:v:0','-an',
                '-vf','scale=540:-2:flags=lanczos,fps=60,tpad=stop_mode=clone:stop_duration=1',
                '-c:v','libx264','-preset','veryfast','-crf','17','-pix_fmt','yuv420p',
                '-movflags','+faststart',preview],check=True)
    sp.run(['ffmpeg','-v','error','-y','-ss',str(at),'-i',preview,'-frames:v','1','-q:v','2',cover],check=True)
    device = 'iPhone' if source.suffix == '.mov' else 'Android'
    cards[key] = f'''<article>
    <h2><span>{key}</span> {escape(title)}</h2>
    <video id="{key}" src="preview/{preview.name}" poster="preview/{cover.name}" controls muted playsinline loop preload="none" aria-label="{escape(title)}"></video>
    <p>{escape(desc)}</p><a href="{source.name}">Оригинал · {device} ↗</a></article>'''

# A retake directory can contain just one scene or a subset of a group.
buttons = []
for group in [('V1', 'V2'), ('V3', 'V4', 'V5')]:
    available = [key for key in group if key in cards]
    if len(available) > 1:
        buttons.append(f'''<button onclick="sync('{" ".join(available)}')">{" + ".join(available)}</button>''')

page = '''<!doctype html>
<html lang="ru"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>__TITLE__</title>
<style>
*{box-sizing:border-box}body{font:15px/1.45 system-ui,sans-serif;background:#101419;color:#f5f7fb;margin:0 auto;padding:24px;max-width:1540px}
header{display:flex;align-items:center;gap:12px;flex-wrap:wrap;margin-bottom:20px}
h1{font-size:clamp(18px,3vw,26px);margin:0 auto 0 0}
button{color:inherit;background:#243342;border:1px solid #405064;padding:9px 14px;border-radius:12px;cursor:pointer;font:inherit}
main{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(240px,100%),1fr));gap:32px 22px}
video{display:block;width:100%;aspect-ratio:0.46;border-radius:16px;background:#050609;object-fit:contain}
article{display:flex;flex-direction:column}h2{font-size:16px;font-weight:600;margin:0 0 12px}
a,span{color:#8ec4ff;text-decoration:none}span{margin-right:6px;font-variant-numeric:tabular-nums}
p{margin:10px 0;color:#ced5df}a{margin-top:auto}a:hover{text-decoration:underline}
</style><header><h1>__TITLE__</h1>
__BUTTONS__
<button onclick="pauseAll()">Пауза</button></header><main>__CARDS__</main>
<script>
const videos=[...document.querySelectorAll('video')];
function pauseAll(){ videos.forEach(v=>v.pause()) }
function sync(ids){
  pauseAll();
  const group=ids.split(' ').map(id=>document.getElementById(id));
  group[0].scrollIntoView({block:'nearest'});
  group.forEach(v=>{v.currentTime=0;v.play()});
}
</script></html>'''
page = page.replace('__TITLE__', page_title).replace('__BUTTONS__', '\n'.join(buttons))
(root / 'index.html').write_text(page.replace('__CARDS__', '\n'.join(cards.values())))
