import sys
import json
from PIL import Image

im1_path, im2_path, box_path = sys.argv[1:]

im1 = Image.open(im1_path).convert("RGB")
im2 = Image.open(im2_path).convert("RGB")

with open(box_path, "r") as f:
    data = json.load(f)

for box in data["boxes"]:
    x1 = box["x_min"]
    y1 = box["y_min"]
    x2 = box["x_max"]
    y2 = box["y_max"]

    crop = im2.crop((x1, y1, x2, y2))
    im1.paste(crop, (x1, y1))

im1.save("composed.png")
