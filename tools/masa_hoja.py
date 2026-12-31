"""Las hojas de la masa de mutágeno (scripts/zombis/zombi_masa.gd), con sus animaciones de PixelLab (assets/sources/masa-gpt/pixellab/tN, una
carpeta por animación; textos en textos-pixellab.txt). Una por tamaño: assets/sprites/masa-0.png (la grande) a masa-3.png (la pequeña).
Cada fila es una animación, en el orden de FILAS; las direcciones que faltan (las dos pequeñas) las hace el juego en espejo.
De cada lengüetazo se quedan 11 fotogramas: 4 de aviso, 4 con la lengua fuera (el segundo ya la tiene entera) y 3 recogiéndola.
Imprime lo que hay que copiar en zombi_masa.gd (casilla y pies) y hasta dónde llega cada lengua desde los pies.
Uso: py tools/masa_hoja.py"""
from PIL import Image
import os

DE = "assets/sources/masa-gpt/pixellab"
LADO = [(208, 148), (160, 114), (132, 94), (132, 94)]   # el lienzo y la fila donde pisa
FILAS = ["reposo", "andar", "fin", "lengua-este", "lengua-sureste", "lengua-sur", "lengua-noreste", "lengua-norte",
         "lengua-oeste", "lengua-suroeste", "lengua-noroeste"]


def reparte(a, b, n):   # n fotogramas repartidos de a a b
    b = max(a, b)
    return [round(a + (b - a) * i / max(n - 1, 1)) for i in range(n)]


def limpia(im):
    im = im.convert("RGBA")
    im.putalpha(im.split()[3].point(lambda v: 255 if v > 110 else 0))
    return im


def rosa(im, pie):   # los puntos de la lengua, desde el centro de los pies
    px = im.load()
    return [(x - im.width // 2, y - pie) for y in range(im.height) for x in range(im.width)
            if px[x, y][3] and px[x, y][0] > 120 and px[x, y][1] < 90 and px[x, y][0] > px[x, y][2] * 1.12]


for t, (lado, pie) in enumerate(LADO):
    filas, llega = [], {}
    for f in FILAS:
        c = f"{DE}/t{t}/" + ({3: "muerte"}.get(t, "partir") if f == "fin" else f)
        if not os.path.isdir(c):
            continue
        ims = [limpia(Image.open(f"{c}/{i}.png")) for i in range(len(os.listdir(c)))]
        if f in ("reposo", "andar"):
            ims = ims[:8]
        elif f == "fin":
            ims = ims[1:]
        else:
            d = {"este": (1, 0), "oeste": (-1, 0), "sur": (0, 1), "norte": (0, -1)}
            v = d.get(f[7:]) or ((0.7 if "este" in f[-4:] and "oeste" not in f else -0.7), 0.7 if "sur" in f else -0.7)
            m = [max([x * v[0] + y * v[1] for x, y in rosa(i, pie)] or [-99]) for i in ims]
            cuerpo = m[0]
            tope = max(m)
            fuera = [i for i, k in enumerate(m) if k > cuerpo + (tope - cuerpo) * 0.8]
            a, b = fuera[0], fuera[-1]
            orden = reparte(1, a - 2, 4) + [a - 1, a, (a + b) // 2, b] + reparte(min(b + 1, 15), 15, 3)
            llega[f[7:]] = round(tope)
            ims = [ims[i] for i in orden]
        filas.append(ims)
    # la casilla justa, con el centro de los pies siempre en el mismo sitio
    cajas = [i.getbbox() for r in filas for i in r]
    medio = max(max(lado // 2 - c[0], c[2] - lado // 2) for c in cajas)
    arriba, abajo = min(c[1] for c in cajas), max(c[3] for c in cajas)
    w, h = medio * 2, abajo - arriba
    hoja = Image.new("RGBA", (w * max(len(r) for r in filas), h * len(filas)), (0, 0, 0, 0))
    for y, r in enumerate(filas):
        for x, i in enumerate(r):
            hoja.paste(i.crop((lado // 2 - medio, arriba, lado // 2 + medio, abajo)), (x * w, y * h))
    hoja.save(f"assets/sprites/masa-{t}.png", optimize=True)
    print(f"masa-{t}: casilla Vector2({w}, {h}), pisa en {pie - arriba}, hoja {hoja.size}, filas {len(filas)}, llega {llega}")

# el reposo de la grande, para su ficha del bestiario (scripts/datos/bestiario.gd); después, py tools/recortes_bestiario.py
def ficha(w, h, n=8):
    t = '[gd_resource type="SpriteFrames" load_steps=%d format=3]\n\n[ext_resource type="Texture2D" path="res://assets/sprites/masa-0.png" id="hoja"]\n' % (n + 2)
    for i in range(n):
        t += '\n[sub_resource type="AtlasTexture" id="t%d"]\natlas = ExtResource("hoja")\nregion = Rect2(%d, 0, %d, %d)\n' % (i, i * w, w, h)
    fotos = ", ".join('{"duration": 1.0, "texture": SubResource("t%d")}' % i for i in range(n))
    t += '\n[resource]\nanimations = [{"frames": [%s], "loop": true, "name": &"reposo_s", "speed": 8.0}]\n' % fotos
    open("assets/sprites/zombi-masa.tres", "w", encoding="utf-8", newline="\n").write(t)


ficha(192, 145)
