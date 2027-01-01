# bind LEFT RIGHT SHADOW OUT: puts the engraved page and the woodcut side by side, with the shadow in the gutter. With whatever the system has:
# GdkPixbuf (every GTK desktop), Pillow, ImageMagick or ffmpeg
bind() {
  python3 - "$@" 2>/dev/null <<'PY' && return
import sys
l, r, s, out = sys.argv[1:]
try:
    import gi; gi.require_version("GdkPixbuf", "2.0")
    from gi.repository import GdkPixbuf as G
    a, b, c = map(G.Pixbuf.new_from_file, (l, r, s)); w, h = a.get_width(), a.get_height(); k = c.get_width()
    p = G.Pixbuf.new(G.Colorspace.RGB, False, 8, w + b.get_width(), h); a.copy_area(0, 0, w, h, p, 0, 0); b.copy_area(0, 0, b.get_width(), h, p, w, 0)
    c = c.scale_simple(k, h, G.InterpType.BILINEAR); c.composite(p, w - k // 2, 0, k, h, w - k // 2, 0, 1, 1, G.InterpType.NEAREST, 255); p.savev(out, "jpeg", ["quality"], ["90"])
except Exception:
    from PIL import Image
    a, b, c = Image.open(l).convert("RGB"), Image.open(r).convert("RGB"), Image.open(s).convert("RGBA"); p = Image.new("RGB", (a.width + b.width, a.height)); p.paste(a, (0, 0)); p.paste(b, (a.width, 0))
    c = c.resize((c.width, a.height)); p.paste(c, (a.width - c.width // 2, 0), c); p.save(out, quality=90, progressive=False)
PY
  local m; for m in magick convert; do command -v $m >/dev/null 2>&1 || continue
    $m "$1" "$2" +append \( "$3" -resize '104x1200!' \) -gravity West -geometry "+$(( $(od -An -tu1 -j18 -N2 "$1" | awk '{print $1*256+$2}') - 52 ))+0" -composite -interlace none -quality 90 "$4" 2>/dev/null && return; done
  if command -v ffmpeg >/dev/null 2>&1; then ffmpeg -v error -y -i "$1" -i "$2" -i "$3" -filter_complex "[0]format=rgb24[a];[1]format=rgb24[b];[a][b]hstack[p];[2]scale=104:1200[g];[p][g]overlay=main_w-956-52:0,format=yuvj420p" -frames:v 1 -q:v 2 "$4" </dev/null 2>/dev/null && return; fi
  return 1
}
