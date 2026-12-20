# La planta madre del invernadero de la torre (21 dic, el dueño; peligros/planta_madre.gd): las hojas del latido de sus raíces.
# La flor y sus hojas no se mueven nunca (el dueño: «la planta no se tiene que mover; las raíces son las que tienen que palpitar,
# hincharse y deshincharse como venas»). Las raíces las anima PixelLab (animate_image sobre cada estado, 8 fotogramas, en
# assets/sources/planta-madre-gpt/pixellab/raices-<estado>/1.png...8.png; el 0 es el dibujo de entrada), y como PixelLab redibuja la
# imagen entera, encima de cada fotograma se pega la flor con sus hojas del dibujo de GPT, quieta (la máscara: lo verde, lo morado,
# lo rojo y lo claro del medio de la planta viva, con los huecos de dentro rellenos; vale para todos los estados, que encajan uno
# encima de otro). Lo morado o verde que PixelLab deja fuera de la máscara (la flor, un pelo movida), se cambia por lo del dibujo.
# Sale una hoja por estado, con los 8 fotogramas en fila: assets/sprites/planta-madre-<estado>-latido.png. La muerta no late.
# Y la tira de raíces de la pared (raices-pared, de muebles_gpt.py), que late igual (pixellab/raices-pared; la segunda toma, con el
# latido más fuerte: la primera casi no se movía): sus 8 fotogramas, uno DEBAJO de otro (planta-madre-raices-pared-latido.png), para
# que el juego la repita de lado a lado por toda la pared escogiendo la fila. La seca no late.
#   py tools/planta_madre.py   (y luego Godot --headless --path . --import)
import colorsys
from collections import deque
from PIL import Image, ImageFilter

ESTADOS = ["viva", "marchita1", "marchita2", "marchita3"]
FOTOGRAMAS = 8
ORIGEN = "assets/sources/planta-madre-gpt/pixellab/raices-%s/%d.png"
DIBUJO = "assets/sprites/planta-madre-%s.png"
HOJA = "assets/sprites/planta-madre-%s-latido.png"
CENTRO = (78, 52, 50, 36)   # la elipse donde están la flor y sus hojas (x, y, radio de ancho, radio de alto), en píxeles del dibujo


def mascara(im):
    W, H = im.size
    px = im.load()
    m = Image.new("L", im.size, 0)
    mp = m.load()
    cx, cy, rx, ry = CENTRO
    for y in range(H):
        for x in range(W):
            r, g, b, a = px[x, y]
            if a == 0 or ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 > 1:
                continue
            v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)[2]
            if (g >= r and g > b) or (b > g + 25 and r > g + 25 and v > 0.35) or (r > g + 60 and r > b + 30) or v > 0.75:
                mp[x, y] = 255
    m = m.filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.MinFilter(5))
    # los huecos de dentro (la boca, las sombras entre hojas): lo que no se llega desde el borde, también
    mp = m.load()
    fuera = set()
    cola = deque([(x, y) for x in range(W) for y in (0, H - 1)] + [(x, y) for y in range(H) for x in (0, W - 1)])
    while cola:
        x, y = cola.popleft()
        if x < 0 or y < 0 or x >= W or y >= H or (x, y) in fuera or mp[x, y]:
            continue
        fuera.add((x, y))
        cola.extend(((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)))
    for y in range(H):
        for x in range(W):
            if (x, y) not in fuera:
                mp[x, y] = 255
    return m.filter(ImageFilter.MaxFilter(5))   # (un poco más ancha: que no asome la flor redibujada)


def de_flor(c):
    r, g, b, a = c
    return a > 0 and ((g >= r and g > b) or (b > g + 25 and r > g + 25 and max(r, g, b) > 115))


m = mascara(Image.open(DIBUJO % "viva").convert("RGBA"))
for estado in ESTADOS:
    dibujo = Image.open(DIBUJO % estado).convert("RGBA")
    dp = dibujo.load()
    W, H = dibujo.size
    hoja = Image.new("RGBA", (W * FOTOGRAMAS, H), (0, 0, 0, 0))
    for i in range(FOTOGRAMAS):
        f = Image.open(ORIGEN % (estado, i + 1)).convert("RGBA")
        fp = f.load()
        for y in range(H):
            for x in range(W):
                if de_flor(fp[x, y]) and not de_flor(dp[x, y]):
                    fp[x, y] = dp[x, y]
        f.paste(dibujo, (0, 0), m)
        # el borde, sin medias tintas (como muebles_gpt.py)
        f.putalpha(f.split()[3].point(lambda v: 255 if v > 110 else 0))
        hoja.paste(f, (i * W, 0))
    hoja.save(HOJA % estado)
    print(f"{HOJA % estado}: {FOTOGRAMAS} de {W}x{H}")

# la tira de la pared
tira = [Image.open("assets/sources/planta-madre-gpt/pixellab/raices-pared/%d.png" % (i + 1)).convert("RGBA") for i in range(FOTOGRAMAS)]
W, H = tira[0].size
hoja = Image.new("RGBA", (W, H * FOTOGRAMAS), (0, 0, 0, 0))
for i, f in enumerate(tira):
    f.putalpha(f.split()[3].point(lambda v: 255 if v > 110 else 0))
    hoja.paste(f, (0, i * H))
hoja.save("assets/sprites/planta-madre-raices-pared-latido.png")
print(f"assets/sprites/planta-madre-raices-pared-latido.png: {FOTOGRAMAS} de {W}x{H}")
