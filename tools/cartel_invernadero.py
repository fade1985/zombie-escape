# El cartel de la puerta del invernadero de Torre Velaria (22 dic): la chapa blanca del cartel del matraz (cartel-matraz.png, de GPT)
# con la flor de la foto del dueño (referencias/cartel-flor.jpg), reducida y con más contraste. Lo cuelga puerta.gd (CARTELES_SALA)
#   py tools/cartel_invernadero.py   → assets/sprites/cartel-invernadero.png
from pathlib import Path
from PIL import Image

RAIZ = Path(__file__).resolve().parent.parent
SPRITES = RAIZ / "assets/sprites"
LADO = 14          # lo que mide la flor, en píxeles (la chapa, 18)
CONTRASTE = 1.5

cartel = Image.open(SPRITES / "cartel-matraz.png").convert("RGBA")
for y in range(2, 16):   # se borra el matraz con el blanco de la chapa
    for x in range(2, 16):
        cartel.putpixel((x, y), (241, 241, 243, 255) if (x + y) % 3 else (244, 244, 246, 255))
for x in range(6, 13):   # (la boca del matraz llega hasta el borde de arriba)
    cartel.putpixel((x, 1), (245, 245, 246, 255))
for x in (9, 10):
    cartel.putpixel((x, 0), (142, 142, 143, 255))
flor = Image.open(RAIZ / "assets/sources/invernadero-gpt/referencias/cartel-flor.jpg").convert("L")
flor = flor.crop(flor.point(lambda v: 255 * (v < 128)).getbbox()).point(lambda v: 255 - v)
tinta = flor.resize((LADO, LADO), Image.LANCZOS).point(lambda v: max(0, min(255, int((v - 128) * CONTRASTE + 128))))
cartel.paste(Image.new("RGBA", (LADO, LADO), (20, 20, 22, 255)), (2, 2), tinta)
cartel.save(SPRITES / "cartel-invernadero.png")
print("cartel-invernadero.png")
