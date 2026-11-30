# La puerta blindada de la cámara acorazada de la joyería, de frente (30 nov, el dueño; de GPT, desde una foto suya de una puerta
# acorazada: assets/sources/centro/joyeria-puerta-camara-gpt.webp, la hoja sola, de acero antracita, con las bisagras a la
# izquierda, el volante de tres brazos, el teclado, la cerradura, el tirador y una mano de sangre). Reducida MEZCLANDO colores
# (LANCZOS, alfa premultiplicado, «como los muebles») a 28 × 43 píxeles, que en el juego son 56 × 86 unidades: la hoja de un hueco
# de 2 casillas, como las demás puertas (mapa/puerta_bano.gd, acero_de_frente). Al abrirse gira sobre sus bisagras como ellas, y se
# le ve lo grueso que es: su canto y su cara de arriba (mapa/puerta_bano.gd, acero_abierta), con la franja de acero del canto de GPT
# (joyeria-puerta-camara-canto-gpt.webp), sin los cierres que salían de ella (los cierres van metidos en el canto, los pinta el juego):
# 8 × 43 píxeles
#   py tools/puerta_camara_joyeria.py   (y luego Godot --headless --path . --import)
from collections import deque
from PIL import Image

HOJA = ("assets/sources/centro/joyeria-puerta-camara-gpt.webp", "assets/sprites/puerta-camara-joyeria.png", (28, 43))
CANTO = ("assets/sources/centro/joyeria-puerta-camara-canto-gpt.webp", "assets/sprites/puerta-camara-joyeria-canto.png", (8, 43))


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


def reducir(im, tamano):
	s = im.convert("RGBa").resize(tamano, Image.LANCZOS).convert("RGBA")
	s.putalpha(s.split()[3].point(lambda v: 255 if v > 110 else 0))
	return s


origen, salida, tamano = HOJA
hoja = quitar_fondo(Image.open(origen).convert("RGBA"))
reducir(hoja.crop(hoja.getbbox()), tamano).save(salida)
print(f"{salida}: {tamano}")

origen, salida, tamano = CANTO
canto = quitar_fondo(Image.open(origen).convert("RGBA"))
canto = canto.crop(canto.getbbox())
w, h = canto.size
# lo que es canto: las columnas llenas casi de arriba abajo; a su derecha, los cierres
lleno = [sum(1 for y in range(h) if canto.getpixel((x, y))[3]) / h for x in range(w)]
borde = max(x for x in range(w) if lleno[x] > 0.6) + 1
reducir(canto.crop((0, 0, borde, h)), tamano).save(salida)
print(f"{salida}: {tamano}, canto de {borde} de {w}")
