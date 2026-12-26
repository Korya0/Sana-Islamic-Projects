#!/usr/bin/env python3
"""Crop empty canvas, strip dead data, minify, and verify a Lottie file.
Usage: optimize.py in.json outdir [--pad 1] [--keep-names] [--no-crop]
Needs: pip install rlottie-python pillow
"""
import argparse, copy, gzip, json, math, os, zipfile
from PIL import Image, ImageChops
from rlottie_python import LottieAnimation

def dumps(d):
    return json.dumps(d, separators=(",", ":"), ensure_ascii=False)

def frames(d, scale):
    a = LottieAnimation.from_data(dumps(d))
    size = (round(d["w"] * scale), round(d["h"] * scale))
    for i in range(int(math.ceil(d["op"] - d.get("ip", 0) - 0.01))):
        yield a.render_pillow_frame(frame_num=i, width=size[0], height=size[1]).convert("RGBA")

def bbox(d, scale):
    # render on an enlarged canvas so content that overflows is detected too
    box = None
    for f in frames(d, scale):
        b = f.getchannel("A").getbbox()
        if b:
            box = b if box is None else (min(box[0], b[0]), min(box[1], b[1]), max(box[2], b[2]), max(box[3], b[3]))
    return box

def shift(layer, dx, dy):
    p = layer["ks"]["p"]
    if p.get("s") is True:  # split x/y position
        for axis, delta in (("x", dx), ("y", dy)):
            c = p[axis]
            if c.get("a"):
                for k in c["k"]:
                    for key in ("s", "e"):
                        if key in k: k[key] = [k[key][0] + delta]
            else:
                c["k"] += delta
    elif p.get("a"):
        for k in p["k"]:
            for key in ("s", "e"):
                if key in k: k[key] = [k[key][0] + dx, k[key][1] + dy] + k[key][2:]
    else:
        p["k"] = [p["k"][0] + dx, p["k"][1] + dy] + p["k"][2:]

def crop(d, pad):
    s = 6
    x0, y0, x1, y1 = bbox(d, s)
    x0, y0 = math.floor(x0 / s) - pad, math.floor(y0 / s) - pad
    x1, y1 = math.ceil(x1 / s) + pad, math.ceil(y1 / s) + pad
    # never grow past the original canvas
    x0, y0, x1, y1 = max(x0, 0), max(y0, 0), min(x1, d["w"]), min(y1, d["h"])
    out = copy.deepcopy(d)
    for l in out["layers"]:
        if "parent" not in l:
            shift(l, -x0, -y0)
    out["w"], out["h"] = x1 - x0, y1 - y0
    return out, (x0, y0, x1, y1)

def drop_dead(d):
    parents = {l.get("parent") for l in d["layers"]}
    mattes = any("tt" in l or "td" in l for l in d["layers"])
    if mattes: return d
    d["layers"] = [l for l in d["layers"] if l.get("ind") in parents or
                   (l.get("ip", 0) < d["op"] and l.get("op", d["op"]) > d.get("ip", 0))]
    return d

def has_expr(o):
    if isinstance(o, dict):
        return ("k" in o and isinstance(o.get("x"), str)) or any(map(has_expr, o.values()))
    return isinstance(o, list) and any(map(has_expr, o))

def strip(o, names):
    if isinstance(o, list): return [strip(v, names) for v in o]
    if isinstance(o, float):
        r = round(o, 3)
        return int(r) if r == int(r) else r
    if not isinstance(o, dict): return o
    junk = {"mn", "ix", "cix", "np", "meta"} | ({"nm"} if names else set())
    return {k: strip(v, names) for k, v in o.items()
            if k not in junk and not (k in ("hd", "hasMask") and v is False) and not (k == "ef" and v == [])}

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("src"); ap.add_argument("outdir")
    ap.add_argument("--pad", type=int, default=1)
    ap.add_argument("--keep-names", action="store_true", help="keep layer names (runtime recolor / keypaths)")
    ap.add_argument("--no-crop", action="store_true")
    a = ap.parse_args()
    src = json.load(open(a.src, encoding="utf-8"))
    d, box = (copy.deepcopy(src), (0, 0, src["w"], src["h"])) if a.no_crop else crop(src, a.pad)
    d = drop_dead(d)
    d = strip(d, names=not (a.keep_names or has_expr(src)))

    # verify: new frames must match the same region of the original
    s, worst, n = 4, 0.0, 0
    for i, (f, g) in enumerate(zip(frames(src, s), frames(d, s))):
        ref = f.crop(tuple(v * s for v in box))
        diff = ImageChops.difference(ref.convert("RGBa"), g.convert("RGBa"))
        bad = sum(1 for px in diff.getdata() if max(px) > 40)
        worst = max(worst, bad / (g.width * g.height)); n = i + 1

    os.makedirs(a.outdir, exist_ok=True)
    name = os.path.splitext(os.path.basename(a.src))[0]
    text = dumps(d)
    jp = os.path.join(a.outdir, name + ".min.json")
    open(jp, "w", encoding="utf-8").write(text)
    lp = os.path.join(a.outdir, name + ".lottie")
    with zipfile.ZipFile(lp, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        z.writestr("manifest.json", dumps({"version": "1", "generator": "lottie-maker", "animations": [{"id": name}]}))
        z.writestr(f"animations/{name}.json", text)

    # preview sheet
    fs = list(frames(d, 3))
    pick = [fs[round(i * (len(fs) - 1) / 7)] for i in range(8)]
    w, h = pick[0].size
    sheet = Image.new("RGB", (w * 4 + 50, h * 2 + 30), (120, 120, 120))
    for i, f in enumerate(pick):
        tile = Image.new("RGBA", (w, h), "white"); tile.alpha_composite(f)
        sheet.paste(tile.convert("RGB"), (10 + (i % 4) * (w + 10), 10 + (i // 4) * (h + 10)))
    sheet.save(os.path.join(a.outdir, name + ".preview.png"))

    print(f"canvas {src['w']}x{src['h']} -> {d['w']}x{d['h']} (crop box {box})")
    print(f"layers {len(src['layers'])} -> {len(d['layers'])}")
    print(f"size: original {os.path.getsize(a.src)} B, min.json {os.path.getsize(jp)} B, "
          f"gzip {len(gzip.compress(text.encode(), 9))} B, .lottie {os.path.getsize(lp)} B")
    print(f"verify: {n} frames, worst differing pixels {worst:.3%}")

if __name__ == "__main__":
    main()
