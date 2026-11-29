# La puerta blindada de la cámara acorazada de la joyería, de frente (30 nov, el dueño; de GPT, desde una foto suya de la puerta
# de una cámara de banco: assets/sources/centro/joyeria-puerta-camara-gpt.webp, una plancha de acero cuadrada con remaches, la
# puerta redonda, las bisagras a la izquierda, la rueda, las barras de cierre y una mano de sangre). Reducida MEZCLANDO colores
# (LANCZOS, alfa premultiplicado, «como los muebles») a 44 × 43 píxeles, que en el juego son 88 × 86 unidades: la hoja de un hueco
# de 3 casillas (mapa/puerta_bano.gd, acero_de_frente). Y la abierta (joyeria-puerta-camara-abierta-gpt.webp: la misma plancha con
# la puerta redonda abierta hacia la izquierda y los lingotes dentro), del mismo tamaño, que se ve al abrirse
#   py tools/puerta_camara_joyeria.py   (y luego Godot --headless --path . --import)
from collections import deque
from PIL import Image

PUERTAS = [("assets/sources/centro/joyeria-puerta-camara-gpt.webp", "assets/sprites/puerta-camara-joyeria.png"),
	("assets/sources/centro/joyeria-puerta-camara-abierta-gpt.webp", "assets/sprites/puerta-camara-joyeria-abierta.png")]
TAMANO = (44, 43)


def quitar_fondo(im):
    """El negro puro que se llega desde el borde, transparente."""
    px = im.load()
    w, h = im.size
    hecho = bytearray(w * h)
    cola = deque([(x, y) for x in range(w) for y in (0, h - 1)] + [(x, y) for y in range(h) for x in (0, w - 1)])
    while cola:
        x, y = cola.popleft()
        if x < 0 or y < 0 or x >= w or y >= h or hecho[y * w + x] or max(px[x, y][:3]) >= 8:
            continue
        hecho[y * w + x] = 1
        cola.extend(((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)))
    for y in range(h):
        for x in range(w):
            if hecho[y * w + x]:
                px[x, y] = (0, 0, 0, 0)
    return im


for origen, salida in PUERTAS:
	hoja = quitar_fondo(Image.open(origen).convert("RGBA"))
	hoja = hoja.crop(hoja.getbbox())
	s = hoja.convert("RGBa").resize(TAMANO, Image.LANCZOS).convert("RGBA")
	s.putalpha(s.split()[3].point(lambda v: 255 if v > 110 else 0))
	s.save(salida)
	print(f"{salida}: {s.size}")
