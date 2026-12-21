#!/usr/bin/env python3
"""Stages build/web as build/artifact for the claude.ai artifact host (M1-22c).

The host serves no .pck files, so the Godot pack becomes pack.js (base64) and index.html gets a
small fetch shim that hands it to the loader. Run after the Web export."""
import base64, pathlib, shutil

ROOT = pathlib.Path(__file__).resolve().parent.parent
WEB, OUT = ROOT / "build/web", ROOT / "build/artifact"
FILES = ["index.html", "index.js", "index.wasm", "index.audio.worklet.js",
         "index.audio.position.worklet.js", "index.png", "index.icon.png"]
SEARCH = ("A small pixel-art life sim in three-ink retro style. You watch an overworked office worker's day "
          "on one monitor: close browser tabs, answer chat and mail mini-games, resist flash deals and limited "
          "perfume editions, and watch her heap of stuff grow. A browser game built with Godot.")
SHIM = '''<script src="pack.js"></script>
		<script>
		// hand the loader the pack from pack.js whenever it asks for index.pck
		{
			const raw = Uint8Array.from(atob(window.PILE_PCK), (c) => c.charCodeAt(0));
			const real = window.fetch.bind(window);
			window.fetch = (url, opts) => String(url).split('?')[0].endsWith('index.pck')
				? Promise.resolve(new Response(raw, { status: 200, headers: { 'Content-Type': 'application/octet-stream', 'Content-Length': String(raw.length) } }))
				: real(url, opts);
		}
		</script>
		<script src="index.js"></script>'''

shutil.rmtree(OUT, ignore_errors=True)
OUT.mkdir(parents=True)
for f in FILES:
    shutil.copy(WEB / f, OUT / f)
(OUT / "pack.js").write_text("// The game's data pack (Godot .pck), base64, served as a script because the host serves no .pck files.\n"
                             "window.PILE_PCK = \"" + base64.b64encode((WEB / "index.pck").read_bytes()).decode() + "\";\n")
html = (OUT / "index.html").read_text()
html = html.replace("<title>PILE OF LIFE</title>", f'<title>Pile of Life</title>\n\t\t<meta name="claude:search" content="{SEARCH}">', 1)
assert html.count('<script src="index.js"></script>') == 1
(OUT / "index.html").write_text(html.replace('<script src="index.js"></script>', SHIM))
print("staged", OUT)
