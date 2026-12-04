import sys
import json
import numpy as np
from PIL import Image
from skimage.metrics import (
    mean_squared_error,
    peak_signal_noise_ratio,
    structural_similarity
)

im1_path, im2_path, fname = sys.argv[1:]
im1 = np.array(Image.open(im1_path).convert("RGB"))
im2 = np.array(Image.open(im2_path).convert("RGB"))

mse = mean_squared_error(im1, im2)

psnr = peak_signal_noise_ratio(im1, im2, data_range=255)

ssim = structural_similarity(im1, im2, channel_axis=-1, data_range=255)

results = {
    "mse":mse,
    "psnr":psnr,
    "ssim":ssim
}

with open(f"{fname}.json","w") as f:
    json.dump(results,f,indent=4)
