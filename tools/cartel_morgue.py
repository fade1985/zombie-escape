# El cartel de la puerta de la morgue de Torre Velaria (23 dic): la chapa blanca del cartel del matraz (cartel-matraz.png, de GPT) con
# los cuatro nichos del dibujo del dueño (referencias/cartel-nichos.png). A 14 píxeles, reducido se emborronaba: va calcado a mano,
# cada nicho con su marco, su puerta y su tirador. Lo cuelga puerta.gd (CARTELES_SALA)
#   py tools/cartel_morgue.py   → assets/sprites/cartel-morgue.png
from pathlib import Path
from PIL import Image

SPRITES = Path(__file__).resolve().parent.parent / "assets/sprites"
COLOR = {"#": (20, 20, 22, 255), "g": (92, 95, 99, 255), "o": (214, 221, 226, 255), ".": (250, 251, 255, 255)}
NICHO = ["#######",
         "#ooooo#",
         "#o...o#",
         "#.#.#.#",
         "#.###.#",
         "#ooooo#",
         "#######"]

cartel = Image.open(SPRITES / "cartel-matraz.png").convert("RGBA")
for y in range(2, 16):   # se borra el matraz con el blanco de la chapa
    for x in range(2, 16):
        cartel.putpixel((x, y), (241, 241, 243, 255) if (x + y) % 3 else (244, 244, 246, 255))
for x in range(6, 13):   # (la boca del matraz llega hasta el borde de arriba)
    cartel.putpixel((x, 1), (245, 245, 246, 255))
for x in (9, 10):
    cartel.putpixel((x, 0), (142, 142, 143, 255))
for oy in (0, 6):   # (el marco de en medio, compartido: 13 píxeles en total)
    for ox in (0, 6):
        for y, fila in enumerate(NICHO):
            for x, c in enumerate(fila):
                cartel.putpixel((3 + ox + x, 3 + oy + y), COLOR[c])
cartel.save(SPRITES / "cartel-morgue.png")
print("cartel-morgue.png", cartel.size)
