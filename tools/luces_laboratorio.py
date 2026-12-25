# Lo que luce de los aparatos del laboratorio de la torre (19 dic, el dueño): sus pantallas, pilotos y botones, en una capa aparte
# (mueble-<tipo>-luz.png) que el juego pinta encima del mueble sin que le afecte la oscuridad (mueble.gd, luz_mueble.gd). Sale del propio
# dibujo del mueble: los píxeles de cada pantalla o botón, avivados, con un resplandor alrededor. Son 8 cuadros, uno al lado del
# otro, que se turnan: los pilotos que parpadean se apagan en algunos.
#   py tools/luces_laboratorio.py [mueble...]   (sin ninguno, todos; después, importar: --headless --path . --import)
# Si se cambia el dibujo de uno de estos muebles, hay que mirar otra vez dónde están sus luces.
import sys

from PIL import Image, ImageFilter

CUADROS = 8
FIJA = "11111111"
LENTO = "11110000"
A_RATOS = "11111011"
DOBLE = "10100000"
# mueble: [(x0, y0, x1, y1, cuándo luce, color)], en píxeles del dibujo, sin contar x1 ni y1. Sin color, el del dibujo, avivado
LUCES = {
    "labbrazo": [(7, 22, 14, 26, FIJA), (7, 27, 9, 29, FIJA), (10, 27, 11, 29, LENTO), (12, 27, 14, 29, A_RATOS)],
    "labcabina": [(73, 27, 79, 33, FIJA), (75, 0, 79, 3, DOBLE), (75, 3, 79, 6, LENTO), (75, 6, 79, 10, FIJA)],
    "labcampana": [(35, 14, 37, 16, FIJA, "#3df05a")],
    "labpanel": [(3, 3, 12, 10, FIJA), (3, 12, 5, 14, LENTO, "#2ef05a"), (6, 15, 9, 18, FIJA)],
    "lablinea": [(108, 11, 117, 16, FIJA), (108, 19, 110, 21, FIJA, "#2ef07a"), (112, 19, 113, 21, LENTO, "#ffb030"), (115, 19, 117, 21, A_RATOS),
                 (112, 23, 115, 26, FIJA), (113, 0, 115, 3, DOBLE), (113, 3, 115, 5, LENTO), (113, 5, 115, 8, FIJA)],
    "labguantes": [(39, 5, 44, 8, FIJA)],
    "labreactor": [(8, 42, 18, 46, FIJA), (14, 48, 16, 50, LENTO, "#3df06a"), (17, 48, 18, 50, A_RATOS, "#ff4040")],
    "lablautoclave": [(35, 10, 41, 14, FIJA), (33, 18, 35, 20, LENTO, "#ff5040"), (36, 18, 39, 20, FIJA, "#3a8cff"), (40, 18, 42, 20, A_RATOS, "#ff5040")],
    "labllavadora": [(9, 6, 13, 9, FIJA)],
    "labrcompactadora": [(2, 18, 4, 20, FIJA, "#58f060"), (2, 20, 4, 22, LENTO, "#ff4030")],
    "labfcongelador": [(5, 17, 9, 19, FIJA)],
    "labfnevera": [(4, 4, 7, 6, FIJA, "#58e0e8"), (11, 4, 12, 6, FIJA, "#ff4848"), (15, 4, 16, 6, LENTO, "#ff4848"),
                   (21, 4, 22, 6, FIJA, "#4a90ff"), (24, 4, 25, 6, A_RATOS, "#4a90ff")],
    # el terrario de la reina del animalario (20 dic, el dueño): sus tres pilotos; reventado, los tres en rojo
    "animterrario": [(77, 71, 79, 74, FIJA, "#4ef03a"), (82, 71, 84, 74, LENTO, "#4ef03a"), (86, 71, 88, 74, A_RATOS, "#ff4040")],
    "animterrario_rota": [(77, 71, 80, 74, LENTO, "#ff3a30"), (82, 71, 85, 74, LENTO, "#ff3a30"), (86, 71, 89, 74, LENTO, "#ff3a30")],
    # y su puesto de vigilancia: las dos pantallas, la barra roja, el piloto del micrófono, los tres botones y el del ordenador
    "animpuesto": [(2, 2, 27, 17, FIJA), (30, 2, 51, 17, FIJA), (52, 3, 54, 17, FIJA), (27, 23, 29, 25, LENTO), (21, 39, 24, 42, FIJA),
                   (27, 39, 29, 42, FIJA), (32, 39, 35, 42, A_RATOS), (19, 52, 20, 53, DOBLE)],
    # los de la morgue (22 dic): el piloto verde de los cajones y la pantalla de la lámpara de autopsias (sus bombillas, en BOMBILLAS; el
    # fuego del incinerador, en FUEGO)
    "morcajones": [(49, 7, 51, 9, A_RATOS, "#4ef03a")],
    "morcajones_abierto": [(49, 7, 51, 9, A_RATOS, "#4ef03a")],
    "morlampara": [(22, 1, 27, 5, FIJA)],
    # los de los dormitorios de ensayo (25 dic): la pantalla del monitor (sus latidos corren: ONDAS) y las seis del puesto, con el piloto del micrófono
    "dormonitor": [(10, 3, 23, 12, FIJA)],
    "dorpuesto": [(5, 1, 34, 15, FIJA), (36, 1, 64, 15, FIJA), (67, 1, 95, 15, A_RATOS), (5, 17, 34, 31, FIJA), (36, 17, 64, 31, FIJA), (67, 17, 95, 31, FIJA),
                  (75, 41, 76, 42, LENTO, "#ff4a40")],
    # los del quirófano (26 dic): los tres pilotos de la mesa de operaciones, la pantalla de la máquina de anestesia (sus líneas corren: ONDAS)
    # y la tira azul del robot
    "quimesa": [(42, 23, 47, 25, FIJA), (48, 23, 50, 25, LENTO)],
    "quianestesia": [(12, 6, 28, 15, FIJA)],
    "quirobot": [(28, 6, 38, 8, FIJA)],
    # y las de las otras estancias del animalario: la pantalla del filtro de aire de las jaulas y la de la báscula, con sus tres botones
    "animfiltro": [(49, 18, 55, 22, FIJA, "#ff6a70")],
    "animbascula": [(2, 2, 9, 5, FIJA, "#35c858"), (3, 6, 4, 7, A_RATOS, "#ff4a40"), (5, 6, 6, 7, LENTO, "#ffc040"), (7, 6, 8, 7, FIJA, "#40f050")],
}
# la gráfica que corre hacia la izquierda: su zona, que da una vuelta entera en los ocho cuadros (sus dos puntas casan)
ONDAS = {"animpuesto": (30, 2, 51, 17), "dormonitor": (10, 3, 23, 12), "quianestesia": (12, 6, 27, 15)}
# la luna morada de la placa de Velaria, también por su color: todo lo morado vivo de esta zona
LUNAS = {"animterrario": (55, 69, 64, 78), "animterrario_rota": (55, 69, 64, 78)}
# lo que se ve tras un cristal con su luz dentro (el terrario entero: para que se vea a la reina a oscuras): su zona y cuánto luce (0-255)
DENTRO = {"animterrario": (4, 10, 116, 65, 120)}
# las dos pantallas de la mesa del microscopio se buscan por su color (no son un rectángulo justo): todo lo azul vivo de esta zona
PANTALLAS_AZULES = {"labmicroscopio": (18, 0, 62, 16)}
# las bombillas de la lámpara de la mesa de operaciones, también por su color: lo cálido y claro de esta zona
BOMBILLAS = {"animoperaciones": (24, 13, 52, 25)}
# las de la lámpara de autopsias, blancas: lo más claro de cada pétalo gris (sin el borde, que es casi igual de claro)
BOMBILLAS_BLANCAS = {"morlampara": (0, 3, 25, 27)}
# el fuego del incinerador de la morgue: todo lo naranja y amarillo de esta zona, que tiembla (cuánto se aviva en cada cuadro)
FUEGO = {"morincinerador": (26, 23, 54, 46)}
TIEMBLA = (1.0, 1.18, 0.9, 1.1, 0.95, 1.22, 0.88, 1.08)


def avivar(c, k=1.18):
    m = max(c[:3]) or 1
    k = min(k, 255 / m)
    return tuple(int(v * k) for v in c[:3]) + (255,)


def rgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5)) + (255,)


for tipo in sys.argv[1:] or sorted(set(LUCES) | set(PANTALLAS_AZULES) | set(BOMBILLAS) | set(BOMBILLAS_BLANCAS) | set(FUEGO)):
    ruta = f"assets/sprites/mueble-{tipo}.png"
    original = Image.open(ruta).convert("RGBA")
    w, h = original.size
    tira = Image.new("RGBA", (w * CUADROS, h), (0, 0, 0, 0))
    for n in range(CUADROS):
        nucleo = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        im = original.copy()
        if tipo in ONDAS:
            x0, y0, x1, y1 = ONDAS[tipo]
            corre = round((x1 - x0) * n / CUADROS)
            for y in range(y0, y1):
                for x in range(x0, x1):
                    im.putpixel((x, y), original.getpixel((x0 + (x - x0 + corre) % (x1 - x0), y)))
        for luz in LUCES.get(tipo, []):
            x0, y0, x1, y1, cuando = luz[:5]
            if cuando[n] != "1":
                continue
            for y in range(y0, y1):
                for x in range(x0, x1):
                    c = im.getpixel((x, y))
                    if c[3]:
                        nucleo.putpixel((x, y), rgb(luz[5]) if len(luz) > 5 else avivar(c))
        if tipo in PANTALLAS_AZULES:
            x0, y0, x1, y1 = PANTALLAS_AZULES[tipo]
            for y in range(y0, y1):
                for x in range(x0, x1):
                    c = im.getpixel((x, y))
                    if c[3] and c[2] >= 170 and c[2] > c[0] * 1.5:
                        nucleo.putpixel((x, y), avivar(c))
        if tipo in BOMBILLAS:
            x0, y0, x1, y1 = BOMBILLAS[tipo]
            for y in range(y0, y1):
                for x in range(x0, x1):
                    c = im.getpixel((x, y))
                    if c[3] and c[0] > 165 and c[0] - c[2] > 9:
                        nucleo.putpixel((x, y), avivar(c))
        if tipo in BOMBILLAS_BLANCAS:
            x0, y0, x1, y1 = BOMBILLAS_BLANCAS[tipo]
            for y in range(y0, y1):
                for x in range(x0, x1):
                    c = im.getpixel((x, y))
                    if c[3] and c[0] > 150 and c[0] >= c[2]:
                        nucleo.putpixel((x, y), rgb("#fffdf0"))
        if tipo in FUEGO:
            x0, y0, x1, y1 = FUEGO[tipo]
            for y in range(y0, y1):
                for x in range(x0, x1):
                    c = im.getpixel((x, y))
                    if c[3] and c[0] > 150 and c[0] > c[2] * 2:
                        nucleo.putpixel((x, y), avivar(c, TIEMBLA[n]))
        if tipo in LUNAS:
            x0, y0, x1, y1 = LUNAS[tipo]
            for y in range(y0, y1):
                for x in range(x0, x1):
                    c = im.getpixel((x, y))
                    if c[3] and c[2] > 140 and c[2] > c[1] * 1.5 and c[0] > 80:
                        nucleo.putpixel((x, y), avivar(c, 1.3))
        # el resplandor: premultiplicado, para que no se oscurezca al difuminar
        halo = nucleo.convert("RGBa").filter(ImageFilter.GaussianBlur(1.8)).convert("RGBA")
        halo.putalpha(halo.split()[3].point(lambda v: min(140, int(v * 1.1))))
        capa = Image.alpha_composite(halo, nucleo)
        if tipo in DENTRO:
            x0, y0, x1, y1, cuanto = DENTRO[tipo]
            dentro = Image.new("RGBA", (w, h), (0, 0, 0, 0))
            trozo = im.crop((x0, y0, x1, y1))
            trozo.putalpha(trozo.split()[3].point(lambda v: cuanto if v else 0))
            dentro.paste(trozo, (x0, y0))
            capa = Image.alpha_composite(dentro, capa)
        tira.paste(capa, (w * n, 0))
    tira.save(ruta.replace(".png", "-luz.png"))
    print(f"{tipo}: {w}x{h}, {CUADROS} cuadros")
