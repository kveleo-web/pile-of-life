"""Text vault lint (M1-38): every string in data/*.json uses only glyphs the bitmap font has,
no placeholder is misspelt, and nothing is longer than the slot it is shown in."""
import json, pathlib, re, sys
ROOT = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
CHARS = set([chr(c) for c in range(32, 127)] + list("’‘“”…–—é·×€£›‹"))
OK_PH = {"word", "name", "first", "role", "coffee", "weekend", "thing", "item", "price", "low", "prop", "for", "promise", "noted", "n", "who"}
LIMITS = {"ping_threads.json": {"in": 130, "calm": 110, "fold": 110, "sharp": 110, "ai": 110},
          "postbox_mails.json": {"subject": 46, "body": 190, "draft": 160, "draft_hedged": 160}}
bad = 0
def walk(o, path, f):
    global bad
    if isinstance(o, str):
        miss = set(o) - CHARS
        if miss and not path.endswith("_doc"):
            print(f, path, "glyphs:", miss, o[:50]); bad += 1
        for ph in re.findall(r"\{(\w+)\}", o):
            if ph not in OK_PH:
                print(f, path, "placeholder:", ph); bad += 1
        key = path.rsplit(".", 1)[-1]
        lim = LIMITS.get(f, {}).get(key)
        if lim and len(o) > lim:
            print(f, path, "too long (%d > %d):" % (len(o), lim), o[:60]); bad += 1
    elif isinstance(o, dict):
        for k, v in o.items(): walk(v, path + "." + k, f)
    elif isinstance(o, list):
        for i, v in enumerate(o): walk(v, path + "[%d]" % i, f)
n = 0
for p in sorted((ROOT / "data").glob("*.json")):
    d = json.loads(p.read_text())
    walk(d, "", p.name)
ids = [t["id"] for t in json.loads((ROOT / "data/ping_threads.json").read_text())["threads"]]
ids += [m["id"] for m in json.loads((ROOT / "data/postbox_mails.json").read_text())["mails"]]
if len(ids) != len(set(ids)):
    print("duplicate ids"); bad += 1
print("text lint:", "ok" if not bad else "%d problems" % bad)
sys.exit(1 if bad else 0)
