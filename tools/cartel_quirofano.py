# El cartel de la puerta del quirófano de Torre Velaria (26 dic): la chapa blanca del cartel del matraz (cartel-matraz.png, de GPT) con la
# mesa de operaciones y su lámpara, de la imagen del dueño (assets/sources/quirofano-gpt/referencias/7-cartel.png), redibujada a mano a
# este tamaño, píxel a píxel (reducida, se empastaba). La cuelga puerta.gd (CARTELES_SALA)
#   py tools/cartel_quirofano.py   → assets/sprites/cartel-quirofano.png
from pathlib import Path
from PIL import Image

SPRITES = Path(__file__).resolve().parent.parent / "assets/sprites"
COLOR = {"#": (20, 20, 22, 255), "o": (190, 198, 205, 255)}
MESA = ["......##......",
        "......##......",
        "....######....",
        "....#....#....",
        "...########...",
        "....#.##.#....",
        "..............",
        "..............",
        "..............",
        "##############",
        "#oooooooooooo#",
        "##############",
        "......##......",
        "......##......",
        "....######...."]

cartel = Image.open(SPRITES / "cartel-matraz.png").convert("RGBA")
for y in range(2, 16):   # se borra el matraz con el blanco de la chapa
    for x in range(2, 16):
        cartel.putpixel((x, y), (241, 241, 243, 255) if (x + y) % 3 else (244, 244, 246, 255))
for x in range(6, 13):   # (la boca del matraz llega hasta el borde de arriba)
    cartel.putpixel((x, 1), (245, 245, 246, 255))
for x in (9, 10):
    cartel.putpixel((x, 0), (142, 142, 143, 255))
for y, fila in enumerate(MESA):
    for x, c in enumerate(fila):
        if c != ".":
            cartel.putpixel((2 + x, 1 + y), COLOR[c])
cartel.save(SPRITES / "cartel-quirofano.png")
print("cartel-quirofano.png", cartel.size)
