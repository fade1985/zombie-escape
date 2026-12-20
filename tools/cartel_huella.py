# El cartel de la puerta del animalario de Torre Velaria (20 dic): la chapa blanca del cartel del matraz (cartel-matraz.png, de GPT)
# con una huella de animal en vez del matraz. Lo cuelga puerta.gd (CARTELES_SALA)
#   py tools/cartel_huella.py   → assets/sprites/cartel-huella.png
from pathlib import Path
from PIL import Image, ImageDraw

SPRITES = Path(__file__).resolve().parent.parent / "assets/sprites"
K = 16   # se dibuja así de grande y se reduce, para que los bordes queden suaves como los del matraz
# la almohadilla y los cuatro dedos, en píxeles del cartel: centro x, centro y, medio ancho, medio alto
TROZOS = [(9, 12.1, 3.3, 2.5), (7.2, 12.9, 1.7, 1.6), (10.8, 12.9, 1.7, 1.6),
          (4.4, 8.6, 1.25, 1.7), (7.2, 5.6, 1.3, 1.9), (10.8, 5.6, 1.3, 1.9), (13.6, 8.6, 1.25, 1.7)]

cartel = Image.open(SPRITES / "cartel-matraz.png").convert("RGBA")
# se borra el matraz con el blanco de la chapa
for y in range(2, 16):
    for x in range(2, 16):
        cartel.putpixel((x, y), (241, 241, 243, 255) if (x + y) % 3 else (244, 244, 246, 255))
for x in range(6, 13):   # (la boca del matraz llega hasta el borde de arriba)
    cartel.putpixel((x, 1), (245, 245, 246, 255))
for x in (9, 10):
    cartel.putpixel((x, 0), (142, 142, 143, 255))
tinta = Image.new("L", (18 * K, 18 * K), 0)
d = ImageDraw.Draw(tinta)
for x, y, a, b in TROZOS:
    d.ellipse([(x - a) * K, (y - b) * K, (x + a) * K, (y + b) * K], fill=255)
tinta = tinta.resize((18, 18), Image.BOX)
cartel.paste(Image.new("RGBA", (18, 18), (20, 20, 22, 255)), (0, 0), tinta)
cartel.save(SPRITES / "cartel-huella.png")
print("cartel-huella.png")
