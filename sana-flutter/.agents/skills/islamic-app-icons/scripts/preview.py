"""Render an icon for dark and light mode, large and at 48px wide. Needs cairosvg."""
import sys, cairosvg
src = open(sys.argv[1], encoding="utf-8").read()
for mode, fg, bg in (("dark", "#8FBF6F", "#121315"), ("light", "#2F5D2A", "#FFFFFF")):
    for size in (512, 48):
        name = f"preview_{mode}_{size}.png"
        cairosvg.svg2png(bytestring=src.replace("currentColor", fg).encode(), output_width=size,
                         background_color=bg, write_to=name)
        print(name)
