# Lo que falta a los muebles de la sala de servidores de la torre (31 dic, el dueño) después de reducirlos (py tools/muebles_gpt.py ser...):
#   - el arco de seguridad, partido en dos mitades (serarco_izq y serarco_der), cada una centrada en su columna: así cada mueble solo choca
#     en su columna y Johnny pasa por debajo del travesaño;
#   - lo que luce a oscuras (mueble-<tipo>-luz.png, luz_mueble.gd): las lucecitas de los armarios, que parpadean (tres cuadros que se
#     turnan), y las pantallas y pilotos de los demás.
#   py tools/servidores.py   (y luego Godot --headless --path . --import)
import json
import os
import random
from PIL import Image, ImageFilter

DIR = "assets/sprites/mueble-%s.png"
COLUMNA = 8        # lo que mide de ancho cada columna del arco
CUADROS = 3        # los de los armarios
APAGADAS = 0.22    # qué parte de las lucecitas está apagada en cada cuadro


def partir_arco():
    im = Image.open(DIR % "serarco").convert("RGBA")
    medio = im.width // 2
    ancho = medio * 2 - COLUMNA   # (la columna, en el centro del lienzo)
    for nombre, trozo, x in [("serarco_izq", im.crop((0, 0, medio, im.height)), ancho - medio),
                             ("serarco_der", im.crop((medio, 0, im.width, im.height)), 0)]:
        lienzo = Image.new("RGBA", (ancho, im.height), (0, 0, 0, 0))
        lienzo.paste(trozo, (x, 0))
        lienzo.save(DIR % nombre)
        with open((DIR % nombre).replace(".png", ".json"), "w", encoding="utf-8", newline="\n") as f:
            json.dump({"cell": [ancho, im.height], "pivot": [ancho // 2, im.height], "scale": 1,
                       "anims": {"idle": {"fps": 1, "dirs": {"south": {"row": 0, "frames": 1}}}}}, f, indent=2)
            f.write("\n")
    for resto in (DIR % "serarco", (DIR % "serarco").replace(".png", ".json")):
        os.remove(resto)


def vivos(im):
    px = im.load()
    return {(x, y) for y in range(im.height) for x in range(im.width)
            if px[x, y][3] and max(px[x, y][:3]) >= 100 and max(px[x, y][:3]) - min(px[x, y][:3]) >= 0.45 * max(px[x, y][:3])}


# Las manchas de píxeles que se tocan: cada lucecita
def luces(puntos):
    quedan, lista = set(puntos), []
    while quedan:
        cola, una = [quedan.pop()], []
        while cola:
            x, y = cola.pop()
            una.append((x, y))
            for v in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if v in quedan:
                    quedan.remove(v)
                    cola.append(v)
        lista.append(sorted(una))
    return sorted(lista)


def capa(im, puntos):
    nucleo = Image.new("RGBA", im.size, (0, 0, 0, 0))
    for x, y in puntos:
        r, g, b, _ = im.getpixel((x, y))
        k = min(1.25, 255 / max(r, g, b))
        nucleo.putpixel((x, y), (int(r * k), int(g * k), int(b * k), 255))
    halo = nucleo.convert("RGBa").filter(ImageFilter.GaussianBlur(1.2)).convert("RGBA")
    halo.putalpha(halo.split()[3].point(lambda v: min(110, int(v * 0.9))))
    return Image.alpha_composite(halo, nucleo)


partir_arco()
cerrado = Image.open(DIR % "serarmario").convert("RGBA")
bombillas = luces(vivos(cerrado))
for nombre in ("serarmario", "serarmario_abierto"):   # (en el abierto, las mismas: los cables, que son de colores vivos, no lucen)
    im = Image.open(DIR % nombre).convert("RGBA")
    dado = random.Random(nombre)
    tira = Image.new("RGBA", (im.width * CUADROS, im.height), (0, 0, 0, 0))
    for i in range(CUADROS):
        encendidas = [p for l in bombillas if dado.random() > APAGADAS for p in l if im.getpixel(p)[3] and max(im.getpixel(p)[:3]) >= 90]
        tira.paste(capa(im, encendidas), (im.width * i, 0))
    tira.save((DIR % nombre).replace(".png", "-luz.png"))
for nombre in ("seraire", "sercuadro", "serbaterias", "serarco_izq", "serarco_der", "sermesa"):
    im = Image.open(DIR % nombre).convert("RGBA")
    puntos = vivos(im)
    if nombre == "sermesa":   # (las pantallas; los cascos y lo de debajo, no)
        puntos = {(x, y) for x, y in puntos if y < 18}
    if nombre == "sercuadro":   # (la señal amarilla y los botones no lucen: solo la pantalla y los pilotos)
        puntos = {(x, y) for x, y in puntos if y < 20}
    capa(im, puntos).save((DIR % nombre).replace(".png", "-luz.png"))
    print(nombre, len(puntos), "píxeles que lucen")
