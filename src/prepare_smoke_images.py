import json
from pathlib import Path

from PIL import Image, ImageDraw


ROOT = Path(__file__).resolve().parents[1]
TEXT_ROOT = ROOT / "data" / "text_json_final"
IMAGE_ROOT = ROOT / "data" / "dataset_image"


def color_for(image_id):
    value = int(str(image_id)[-6:])
    return ((value * 37) % 255, (value * 17) % 255, (value * 73) % 255)


def make_image(image_id):
    path = IMAGE_ROOT / f"{image_id}.jpg"
    if path.exists():
        return

    img = Image.new("RGB", (224, 224), color_for(image_id))
    draw = ImageDraw.Draw(img)
    draw.rectangle((24, 24, 200, 200), outline=(255, 255, 255), width=4)
    draw.text((38, 96), str(image_id)[-8:], fill=(255, 255, 255))
    img.save(path, quality=90)


def main(limit=2):
    IMAGE_ROOT.mkdir(parents=True, exist_ok=True)
    for split in ("train", "valid", "test"):
        records = json.loads((TEXT_ROOT / f"{split}.json").read_text())
        for record in records[:limit]:
            make_image(record["image_id"])


if __name__ == "__main__":
    main()
