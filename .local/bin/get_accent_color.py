from colorthief import ColorThief
from PIL import Image, ImageOps
import colorsys
import argparse
import io

MIN_SATURATION = 0.2
THUMBNAIL_SIZE = 256

def clamp_color(c):
    return tuple(max(0, min(255, round(value))) for value in c[:3])

def brightness(c):
    return sum(v*v for v in c)

def saturation(c):
    red, green, blue = (value / 255 for value in c)
    return colorsys.rgb_to_hsv(red, green, blue)[1]

def score(c):
    return brightness(c) * (0.5 + saturation(c))

def choose_color(colors, mode):
    if mode == "brightest":
        return max(colors, key=brightness)
    if mode == "dominant":
        return colors[0]
    if mode == "saturated":
        return max(colors, key=saturation)
    if mode == "vivid":
        vivid_colors = [color for color in colors if saturation(color) >= MIN_SATURATION]
        return max(vivid_colors or colors, key=score)
    raise ValueError(f"Unknown accent color mode: {mode}")

parser = argparse.ArgumentParser(
    description="Extract an accent color from an image."
)
parser.add_argument("image", help="Path to the image file")
parser.add_argument(
    "mode", nargs="?", default="vivid",
    choices=("vivid", "dominant", "brightest", "saturated"),
    help="Color selection mode (default: vivid)",
)
args = parser.parse_args()

def load_thumbnail(path):
    """Decode once at a small size so palette extraction stays fast."""
    with Image.open(path) as image:
        # Let libjpeg decode large JPEGs at a reduced scale before palette work.
        image.draft("RGB", (THUMBNAIL_SIZE, THUMBNAIL_SIZE))
        image = ImageOps.exif_transpose(image).convert("RGB")
        image.thumbnail((THUMBNAIL_SIZE, THUMBNAIL_SIZE), Image.Resampling.LANCZOS)
        average = clamp_color(image.resize((1, 1), Image.Resampling.LANCZOS).getpixel((0, 0)))
        buffer = io.BytesIO()
        image.save(buffer, format="PNG")
    buffer.seek(0)
    return buffer, average

buffer, average = load_thumbnail(args.image)
try:
    colors = ColorThief(buffer).get_palette(color_count=5)
except Exception:
    # ColorThief ignores near-white pixels, so an all-white wallpaper yields an
    # empty palette. Fall back to the image's average colour.
    colors = [average]
mode = args.mode
accent = clamp_color(choose_color(colors or [average], mode))

print("#%02x%02x%02x" % accent)
