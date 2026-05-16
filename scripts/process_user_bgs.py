import sys
import os
from PIL import Image

W, H = 2560, 1440
TARGET_DIR = "/home/ubuntu/repos/csd/resources/images"

mapping = {
    "1.jpg": "bg_mirage_night.png",
    "2.jpg": "bg_neon_tech.png",
    "3.jpg": "bg_anarchy_ak.png",
    "4.jpg": "bg_golden_operative.png",
    "5.jpg": "bg_cs_clash.png"
}

def process_image(src_path, dst_name):
    print(f"Processing {src_path} -> {dst_name}")
    with Image.open(src_path) as img:
        img = img.convert("RGB")
        # Aspect fill
        iw, ih = img.size
        aspect = iw / ih
        target_aspect = W / H
        
        if aspect > target_aspect:
            # Image is wider
            new_h = ih
            new_w = int(ih * target_aspect)
            left = (iw - new_w) // 2
            img = img.crop((left, 0, left + new_w, ih))
        else:
            # Image is taller
            new_w = iw
            new_h = int(iw / target_aspect)
            top = (ih - new_h) // 2
            img = img.crop((0, top, iw, top + new_h))
            
        img = img.resize((W, H), Image.Resampling.LANCZOS)
        img.save(os.path.join(TARGET_DIR, dst_name), "PNG", optimize=True)

if __name__ == "__main__":
    src_dir = "/home/ubuntu/attachments"
    # The summary said attachments are in ~/attachments/..., let's find them
    # User message hints at specific paths
    paths = [
        "/home/ubuntu/attachments/8dcf019b-78cd-4b51-ab27-6edf2489cfab/1.jpg",
        "/home/ubuntu/attachments/c1ad26a8-e298-4a1a-aeac-f4ea49b3d60e/2.jpg",
        "/home/ubuntu/attachments/24e246d6-b0b9-4d47-afa0-4dfc23fcb224/3.jpg",
        "/home/ubuntu/attachments/d9dc42b1-5a49-4636-9c6f-955955ea6581/4.jpg",
        "/home/ubuntu/attachments/20e370fc-8164-40f0-b52b-42e017b4ecdf/5.jpg"
    ]
    
    for p in paths:
        fname = os.path.basename(p)
        if fname in mapping:
            process_image(p, mapping[fname])
