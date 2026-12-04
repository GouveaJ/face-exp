
import sys
import json
import numpy as np
from PIL import Image
import OpenEXR

im1_path, im2_path, box_path, fname = sys.argv[1:]

try:
    print(im1_path.lower())
    if im1_path.lower().endswith(".exr"):
        raise ValueError("EXR input: use OpenEXR")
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

    im1.save(f"{fname}.png")

except ValueError:
    im1 = OpenEXR.File(im1_path).channels()["RGBA"].pixels.copy()
    im2 = OpenEXR.File(im2_path).channels()["RGBA"].pixels.copy()

    with open(box_path, "r") as f:
        data = json.load(f)

    for box in data["boxes"]:
        x1 = box["x_min"]
        y1 = box["y_min"]
        x2 = box["x_max"]
        y2 = box["y_max"]

        im1[y1:y2, x1:x2] = im2[y1:y2, x1:x2]

    OpenEXR.File(
        {"compression": OpenEXR.ZIP_COMPRESSION},
        {"RGB": im1.astype(np.float32)}
    ).write(f"{fname}.exr")