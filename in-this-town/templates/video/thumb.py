"""thumbnail.jpg: one frame of the video (no captions) with two huge lines of text over it.

    python thumb.py 12.5 "9 LAUGHS" "LEFT!"      time in seconds, then up to two lines
    python thumb.py                              the middle of the video, no text

YouTube wants 1080x1920 and under 2 MB for a Shorts thumbnail; this writes about 300 KB.
"""
import io
import subprocess
import sys

from PIL import Image, ImageDraw, ImageEnhance, ImageFont

import render

t = float(sys.argv[1]) if len(sys.argv) > 1 else render.DUR / 2
texts = sys.argv[2:4]
png = subprocess.run([render.FFMPEG, "-v", "error", "-ss", "%.2f" % t, "-i", "smooth.mp4", "-frames:v", "1",
                      "-f", "image2pipe", "-vcodec", "png", "-"], capture_output=True, check=True).stdout
im = ImageEnhance.Color(Image.open(io.BytesIO(png)).convert("RGB")).enhance(1.15)
d = ImageDraw.Draw(im)
for i, text in enumerate(texts):
    size = 200
    f = ImageFont.truetype(render.FONT, size)
    while f.getlength(text) > render.W - 80:      # keep the words inside the frame
        size -= 8
        f = ImageFont.truetype(render.FONT, size)
    col = (255, 222, 40) if i == 0 else (255, 255, 255)
    d.text((render.W / 2, 170 + i * (size + 20)), text, font=f, anchor="mm", fill=col,
           stroke_width=18, stroke_fill=(15, 15, 25))
im.save("thumbnail.jpg", quality=90)
print("wrote thumbnail.jpg at t=%.2f" % t)
