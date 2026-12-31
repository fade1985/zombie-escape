# El cartel de la puerta de la sala de servidores de Torre Velaria (31 dic): la chapa blanca del cartel del matraz (cartel-matraz.png, de
# GPT) con un armario de servidores, de la imagen del dueño (assets/sources/servidores-gpt/referencias/10-cartel.png), redibujado a mano a
# este tamaño, píxel a píxel (con tres servidores: los cuatro no caben sin empastarse). La cuelga puerta.gd (CARTELES_SALA)
#   py tools/cartel_servidores.py   → assets/sprites/cartel-servidores.png
from pathlib import Path
from PIL import Image

SPRITES = Path(__file__).resolve().parent.parent / "assets/sprites"
NEGRO = (20, 20, 22, 255)
ARMARIO = ["..##########..",
           ".############.",
           ".#..........#.",
           ".#.#.#..###.#.",
           ".#..........#.",
           ".############.",
           ".#..........#.",
           ".#.#.#..###.#.",
           ".#..........#.",
           ".############.",
           ".#..........#.",
           ".#.#.#..###.#.",
           ".#..........#.",
           ".############.",
           "..##......##.."]

cartel = Image.open(SPRITES / "cartel-matraz.png").convert("RGBA")
for y in range(2, 16):   # se borra el matraz con el blanco de la chapa
    for x in range(2, 16):
        cartel.putpixel((x, y), (241, 241, 243, 255) if (x + y) % 3 else (244, 244, 246, 255))
for x in range(6, 13):   # (la boca del matraz llega hasta el borde de arriba)
    cartel.putpixel((x, 1), (245, 245, 246, 255))
for x in (9, 10):
    cartel.putpixel((x, 0), (142, 142, 143, 255))
for y, fila in enumerate(ARMARIO):
    for x, c in enumerate(fila):
        if c != ".":
            cartel.putpixel((2 + x, 1 + y), NEGRO)
cartel.save(SPRITES / "cartel-servidores.png")
print("cartel-servidores.png", cartel.size)
