from PIL import Image, ImageDraw

def generate_logo():
    # Target size 1024x1024 for high-quality source
    size = 1024
    scale = 2  # SVG was 512x512
    
    img = Image.new('RGB', (size, size), color='white')
    draw = ImageDraw.Draw(img)
    
    # helper to scale coordinates
    def s(val): return val * scale

    # 1. Frame (Rounded Rect)
    # x64, y64, w384, h384, rx24, sw24
    frame_box = [s(64), s(64), s(64+384), s(64+384)]
    sw = s(24)
    radius = s(24)
    # Pillow doesn't have a direct "rounded rect stroke" with thickness easily, 
    # we draw a rounded rect then mask inside? 
    # Or just draw a thick rounded rect and then another white one inside?
    # Simple way: use rounded_rectangle with outline and width
    draw.rounded_rectangle(frame_box, radius=radius, outline="black", width=sw)

    # 2. A left bar
    # x180, y160, w48, h208
    draw.rectangle([s(180), s(160), s(180+48), s(160+208)], fill="black")

    # 3. A right bar
    # x284, y160, w48, h208
    draw.rectangle([s(284), s(160), s(284+48), s(160+208)], fill="black")

    # 4. A cross bar
    # x228, y240, w56, h32
    draw.rectangle([s(228), s(240), s(228+56), s(240+32)], fill="black")

    # 5. Bit circle
    # cx256, cy140, r20
    cx, cy, r = s(256), s(140), s(20)
    draw.ellipse([cx-r, cy-r, cx+r, cy+r], fill="black")

    img.save('assets/acbit_logo.png')
    print("Logo saved to assets/acbit_logo.png")

if __name__ == "__main__":
    generate_logo()
