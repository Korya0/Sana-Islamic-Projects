"""Crop the viewBox to the artwork, force currentColor and minify, in place. Needs cairosvg, pillow, scour."""
import io, re, sys, cairosvg
from PIL import Image
from scour import scour

for path in sys.argv[1:]:
    svg = open(path, encoding="utf-8").read()
    before = len(svg.encode())
    x, y, w, h = map(float, re.search(r'viewBox="([^"]+)"', svg).group(1).split())
    root = re.search(r"<svg[^>]*>", svg).group(0)
    clean = re.sub(r'\s(width|height)="[^"]*"', "", root)
    if "fill=" not in clean:
        clean = clean[:-1] + ' fill="currentColor">'
    svg = svg.replace(root, clean)
    scale = 2048 / max(w, h)
    png = cairosvg.svg2png(bytestring=svg.replace("currentColor", "#000").encode(),
                           output_width=round(w * scale), output_height=round(h * scale))
    l, t, r, b = Image.open(io.BytesIO(png)).getchannel("A").getbbox()
    box = (x + l / scale, y + t / scale, (r - l) / scale, (b - t) / scale)
    svg = re.sub(r'viewBox="[^"]+"', 'viewBox="%s"' % " ".join(f"{v:.2f}" for v in box), svg)
    opts = scour.parse_args(["--enable-viewboxing", "--enable-id-stripping", "--enable-comment-stripping",
                             "--remove-metadata", "--strip-xml-prolog", "--indent=none", "--no-line-breaks"])
    svg = scour.scourString(svg, opts).strip()
    open(path, "w", encoding="utf-8").write(svg)
    print(f"{path}: {before} -> {len(svg.encode())} bytes")
