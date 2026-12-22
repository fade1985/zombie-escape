# La camilla de la morgue de la torre, vacía (23 dic): de la que lleva un cuerpo tapado (mueble-morcamilla.png, de muebles_gpt.py) se
# quita el cuerpo y se deja la colchoneta con la sábana arrugada encima. Mide lo mismo, para cambiar un dibujo por otro en el juego
# (scripts/peligros/morgue.gd, cuando se levantan los nomuertos)
#   py tools/camilla_vacia.py   → assets/sprites/mueble-morcamilla_vacia.png
from PIL import Image

im = Image.open("assets/sprites/mueble-morcamilla.png").convert("RGBA")
px = im.load()
W = im.width
BARRA = 13          # la primera fila de la barra de metal de la camilla
LINEA = (24, 25, 34, 255)
SABANA = [(232, 238, 250, 255), (205, 214, 236, 255), (168, 180, 212, 255)]   # luz, medio y sombra
for y in range(BARRA):
    for x in range(W):
        # (los tiradores de los dos extremos se quedan, de la fila 9 para abajo)
        if y < 9 or 4 <= x < W - 5:
            px[x, y] = (0, 0, 0, 0)
# la colchoneta, con la sábana revuelta: más alta donde se ha quedado hecha un burruño, a los pies
for x in range(5, W - 6):
    alto = 3
    if 46 <= x <= 63:
        alto = 3 + [1, 2, 3, 4, 4, 3, 4, 5, 5, 4, 3, 3, 4, 3, 2, 2, 1, 1][x - 46]
    elif 8 <= x <= 20:
        alto = 4          # la almohada
    for i in range(alto):
        y = BARRA - 1 - i
        tono = 0 if i == alto - 1 else 1 if (x + i) % 9 else 2
        if i == 0:
            tono = 2
        px[x, y] = SABANA[tono]
    px[x, BARRA - 1 - alto] = LINEA
for x in (4, W - 6):
    for y in range(BARRA - 3, BARRA):
        px[x, y] = LINEA
im.save("assets/sprites/mueble-morcamilla_vacia.png")
