"""Builds App Store / Play Store images from raw screen renders.

Usage (from the repo root, needs Pillow):
    python3 tool/store/compose.py <raw_dir> <out_dir>

<raw_dir> holds ios_<lang>/ and android_<lang>/ folders written by
tool/screenshots (see tool/store/README.md).
"""

import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

FONTS = Path("assets/fonts")
ICON = Path("assets/icon/icon.png")

BACKGROUND = (243, 237, 229)  # accentSoft
LABEL = (26, 26, 26)
SECONDARY = (122, 117, 109)
ACCENT = (138, 90, 54)

# Store canvas per platform: iPhone 6.9" and a 2:1 Play phone shot.
SIZES = {"ios": (1290, 2796), "android": (1080, 2160)}

# Slide order, raw screen name and copy per language.
SLIDES = [
    ("swipe", {
        "en": ("Swipe to clean\nyour gallery", "Left to delete, right to keep."),
        "tr": ("Kaydır,\ngalerini temizle", "Sola kaydır sil, sağa kaydır tut."),
    }),
    ("review", {
        "en": ("Check everything\nbefore it's gone", "One tap deletes them all, with 30 days to undo."),
        "tr": ("Silmeden önce\nhepsini gözden geçir", "Tek dokunuşla sil, 30 gün içinde geri al."),
    }),
    ("home", {
        "en": ("See the space\nyou've freed", "Your photos never leave your phone."),
        "tr": ("Ne kadar yer\naçtığını gör", "Fotoğrafların telefonundan asla çıkmaz."),
    }),
    ("paywall", {
        "en": ("Go unlimited\nwith Pro", "Screenshots, videos and more, with no daily limit."),
        "tr": ("Pro ile\nsınırsız temizle", "Ekran görüntüleri, videolar ve fazlası, günlük limit yok."),
    }),
]

FEATURE = {
    "en": "Swipe to clean your gallery",
    "tr": "Kaydır, galerini temizle",
}


def font(weight: str, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(str(FONTS / f"Inter-{weight}.ttf"), size)


def draw_text(draw, text, fnt, color, center_x, top, line_gap):
    """Draws centered multi-line text and returns the bottom y."""
    y = top
    for line in text.split("\n"):
        width = draw.textlength(line, font=fnt)
        draw.text((center_x - width / 2, y), line, font=fnt, fill=color)
        y += int(fnt.size * line_gap)
    return y


def wrap(draw, text, fnt, max_width):
    words, lines, line = text.split(), [], ""
    for word in words:
        trial = f"{line} {word}".strip()
        if draw.textlength(trial, font=fnt) <= max_width:
            line = trial
        else:
            lines.append(line)
            line = word
    lines.append(line)
    return "\n".join(lines)


def rounded(image: Image.Image, radius: int) -> Image.Image:
    mask = Image.new("L", image.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, image.width - 1, image.height - 1), radius, fill=255
    )
    out = image.convert("RGBA")
    out.putalpha(mask)
    return out


def with_shadow(canvas: Image.Image, layer: Image.Image, pos, blur: int):
    shadow = Image.new("RGBA", layer.size, (60, 40, 20, 0))
    shadow.putalpha(layer.split()[3].point(lambda a: a * 0.22))
    pad = blur * 3
    padded = Image.new("RGBA", (layer.width + 2 * pad, layer.height + 2 * pad))
    padded.paste(shadow, (pad, pad))
    padded = padded.filter(ImageFilter.GaussianBlur(blur))
    canvas.alpha_composite(padded, (pos[0] - pad, pos[1] - pad + blur))
    canvas.alpha_composite(layer, pos)


def slide(raw: Image.Image, platform: str, headline: str, sub: str):
    width, height = SIZES[platform]
    canvas = Image.new("RGBA", (width, height), BACKGROUND + (255,))
    draw = ImageDraw.Draw(canvas)

    title_font = font("SemiBold", int(width * 0.078))
    sub_font = font("Regular", int(width * 0.036))
    y = draw_text(draw, headline, title_font, LABEL, width / 2, int(height * 0.06), 1.18)
    y += int(height * 0.012)
    sub = wrap(draw, sub, sub_font, width * 0.84)
    y = draw_text(draw, sub, sub_font, SECONDARY, width / 2, y, 1.35)

    if platform == "android":
        raw = rounded(raw, int(raw.width * 0.06))
    top = y + int(height * 0.035)
    bottom_margin = int(height * 0.03)
    scale = min(width * 0.82 / raw.width, (height - top - bottom_margin) / raw.height)
    phone = raw.resize((int(raw.width * scale), int(raw.height * scale)), Image.LANCZOS)
    with_shadow(canvas, phone, ((width - phone.width) // 2, top), int(width * 0.02))
    return canvas.convert("RGB")


def feature_graphic(lang: str) -> Image.Image:
    width, height = 1024, 500
    canvas = Image.new("RGB", (width, height), BACKGROUND)
    icon = rounded(Image.open(ICON).resize((220, 220), Image.LANCZOS), 50)
    canvas.paste(icon, (96, (height - 220) // 2), icon)
    draw = ImageDraw.Draw(canvas)
    draw.text((370, 168), "SnapSweep", font=font("Bold", 76), fill=LABEL)
    draw.text((372, 268), FEATURE[lang], font=font("Regular", 36), fill=SECONDARY)
    return canvas


def main(raw_dir: Path, out_dir: Path):
    for platform in SIZES:
        for lang in ("en", "tr"):
            target = out_dir / platform / lang
            target.mkdir(parents=True, exist_ok=True)
            for index, (name, copy) in enumerate(SLIDES, start=1):
                raw = Image.open(raw_dir / f"{platform}_{lang}" / f"{name}.png")
                headline, sub = copy[lang]
                image = slide(raw, platform, headline, sub)
                image.save(target / f"{index:02d}_{name}.jpg", quality=92)
            if platform == "android":
                feature_graphic(lang).save(target / "feature_graphic.png")
            print(f"{platform}/{lang}: done")


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(sys.argv[2]))
