# La puerta blindada de la cámara acorazada de la joyería, de frente (30 nov, el dueño; de GPT, desde una foto suya de una puerta
# acorazada: assets/sources/centro/joyeria-puerta-camara-gpt.webp, la hoja sola, de acero antracita, con las bisagras a la
# izquierda, el volante de tres brazos, el teclado, la cerradura, el tirador y una mano de sangre). Reducida MEZCLANDO colores
# (LANCZOS, alfa premultiplicado, «como los muebles») a 28 × 43 píxeles, que en el juego son 56 × 86 unidades: la hoja de un hueco
# de 2 casillas, como las demás puertas (mapa/puerta_bano.gd, acero_de_frente). Al abrirse gira sobre sus bisagras como ellas
#   py tools/puerta_camara_joyeria.py   (y luego Godot --headless --path . --import)
from collections import deque
from PIL import Image

ORIGEN = "assets/sources/centro/joyeria-puerta-camara-gpt.webp"
SALIDA = "assets/sprites/puerta-camara-joyeria.png"
TAMANO = (28, 43)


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


hoja = quitar_fondo(Image.open(ORIGEN).convert("RGBA"))
hoja = hoja.crop(hoja.getbbox())
s = hoja.convert("RGBa").resize(TAMANO, Image.LANCZOS).convert("RGBA")
s.putalpha(s.split()[3].point(lambda v: 255 if v > 110 else 0))
s.save(SALIDA)
print(f"{SALIDA}: {s.size} (de {hoja.size})")
