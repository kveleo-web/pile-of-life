"""Heap in three inks (M1-20): convert every heap sprite with convert.py, pack them on one studio
sheet (652x164) and emit run_script chunks under the 20,000-character limit. Slot table SLOTS is
also what the slicer uses. Usage: heap_pack.py <out_dir>  (writes chunk_NN.js and slots.json)."""
import json, pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from convert import convert, rle_script   # noqa: E402

SMALL = ["pile_tab", "pile_mail", "pile_notif", "pile_shard", "pile_bag", "pile_plush", "pile_perfume",
         "pile_gift", "pile_book", "pile_decor"]
PROPS = ["prop_carton_a", "prop_carton_b", "prop_carton_c", "prop_books_a", "prop_books_b",
         "prop_bottle_a", "prop_bottle_b", "prop_bag_a", "prop_bag_b"]
ROWS = [(0, [f"pile_base_{i}" for i in range(4)]),
        (108, PROPS + [f"{n}_lg" for n in SMALL]),
        (144, SMALL)]
SHEET = (652, 164)
LIMIT = 19000


def layout():
    slots, art = {}, {}
    for y, ids in ROWS:
        x = 0
        for sid in ids:
            rows = convert(sid)
            art[sid] = rows
            slots[sid] = [x, y, len(rows[0]), len(rows)]
            x += len(rows[0]) + 4
        assert x - 4 <= SHEET[0], (y, x)
    return slots, art


def chunks(slots, art):
    out, first = [], True
    for sid, (x, y, w, h) in slots.items():
        rows, start = art[sid], 0
        while start < len(rows):
            n = len(rows) - start
            while True:
                body = rle_script(rows[start:start + n], x, y + start, clear=SHEET if first else None)
                if len(body) <= LIMIT or n == 1:
                    break
                n = max(1, n // 2)
            out.append((sid, body))
            first = False
            start += n
    # merge small consecutive chunks into one call
    merged, cur, names = [], "", []
    for sid, body in out:
        if cur and len(cur) + len(body) + 2 > LIMIT:
            merged.append((names, cur)); cur, names = "", []
        cur += ("{" + body + "}\n"); names.append(sid)
    merged.append((names, cur))
    return merged


if __name__ == "__main__":
    d = pathlib.Path(sys.argv[1]); d.mkdir(parents=True, exist_ok=True)
    slots, art = layout()
    calls = chunks(slots, art)
    for i, (names, code) in enumerate(calls):
        (d / f"chunk_{i:02d}.js").write_text(code)
        print(i, len(code), names[0], "..", names[-1])
    (d / "slots.json").write_text(json.dumps(slots))
