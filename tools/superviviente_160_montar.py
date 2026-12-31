"""Un superviviente dibujado a 160 en PixelLab (el técnico, 1 dic), reducido al alto de Johnny y dejado en las carpetas
que lee tools/superviviente.py (como hace medica_gpt_montar.py con los de GPT).

Lee assets/sources/superviviente-<id>-gpt/animaciones/ (lo bajado de PixelLab: rotaciones/<dirección>.png de 160 × 160
con los pies en la fila 158, y andar/, descarga/, caida/ y cable/ con sus frame_NNN.png) y escribe
assets/sources/superviviente-<id>160-48/:
  rotations/   las 8 posturas quietas de 48 × 48 con los pies en la fila 46 (las tres del oeste, en espejo)
  walk/        andar, 8 fotogramas de 48 × 48 (superviviente.py los pone a la altura de los pies)
  accion/      la descarga, 9 fotogramas (el 0, el quieto) en lienzos de 96
  caido/       la caída (solo south), igual
  forzar/      arreglar el cable (south y north), igual: el 0, el quieto; el 1, agacharse; del 2 al 8, el bucle
  cojear/      (la farmacéutica herida, modo esqueleto como el andar) arrastrando la pierna, 8 fotogramas de 48 × 48
  correr/      (la secretaria, cuando huye) igual que cojear
  quemarse/    (el personal del laboratorio, south y east; y hablar, east) como forzar
  teclear/, hablar/, encogido/  (el científico de Velaria, south y north) como forzar: el 0, el quieto, y 8 más
Todo se reduce con la MISMA escala y con la rejilla puesta en el mismo sitio respecto al cuerpo que el dibujo quieto
(cada animación se coloca a 160 midiendo dónde quedó su fotograma 0, que es el quieto), para que no cambie de tamaño
ni tiemble al pasar de uno a otro. Se reduce mezclando colores, como los muebles, con el borde de Johnny
(tools/reducir.py). El fotograma 0 de cada animación es el dibujo quieto ya reducido, tal cual.

Uso: py tools/superviviente_160_montar.py tecnico
     (o py tools/superviviente_160_montar.py assets/sources/tropa-elite-gpt/ → assets/sources/tropa-elite-48;
      el científico de Velaria: assets/sources/cientifico-gpt/ → assets/sources/cientifico-48)
     py tools/superviviente.py tecnico160
     py tools/hacer_frames.py assets/sprites/superviviente-tecnico160
"""
import json, os, shutil, sys
from PIL import Image, ImageOps
from reducir import reducida

QUIEN = sys.argv[1] if len(sys.argv) > 1 else "tecnico"
DE = f"assets/sources/superviviente-{QUIEN}-gpt/animaciones"
A = f"assets/sources/superviviente-{QUIEN}160-48"
if QUIEN.endswith("/"):   # (otro que no es superviviente, por su carpeta: las tropas de élite de Velaria, 6 dic)
    DE, A = QUIEN + "animaciones", QUIEN.rstrip("/").removesuffix("-gpt") + "-48"
VISTAS = ["south", "south-east", "east", "north-east", "north"]
ESPEJO = {"south-west": "south-east", "west": "east", "north-west": "north-east"}
# El contorno negro de PixelLab, fuera antes de reducir (1 dic, lo vio el dueño): reducido se mezclaba con el borde de
# 1 píxel que pone reducir.py y salía un contorno doble, mucho más grueso que el de Johnny y el militar (la segunda fila
# desde el borde, oscura en un 82 % de los píxeles; Johnny, 6 %, y el militar, 30 %). Quitando 2 vueltas de lo oscuro
# pegado al borde se queda en un 35 %; con 3 ya adelgazaban las piernas y las botas
PELAR = 2
OSCURO = 60   # (lo que se toma por contorno: el canal más claro, por debajo de esto)
if os.path.exists(f"{DE}/../tamano.json"):   # ("pelar" en su tamano.json: el informático joven, 0: su contorno ya es fino y con 2 se le comían las gafas negras)
    PELAR = json.load(open(f"{DE}/../tamano.json")).get("pelar", PELAR)
PIES160 = (80, 158 - PELAR)   # los pies en las rotaciones de 160 ya peladas (la fila de debajo de las botas, en medio)
ENSANCHE = 1
ALTO = 46             # lo que mide en el juego, con su borde: lo de Johnny y el militar
if os.path.exists(f"{DE}/../tamano.json"):   # (o lo que diga su tamano.json: el personal del laboratorio, 47)
    TAMANO = json.load(open(f"{DE}/../tamano.json"))
    ALTO = TAMANO.get("alto", ALTO)
    # ("ensanche": 1.15, un 15 % más ancho: el científico, 20 dic, que al lado de Johnny parecía pequeño; ver docs/ZOMBIS_112.md)
    ENSANCHE = TAMANO.get("ensanche", 1)
# el lienzo del dibujo quieto y de andar: 48, o más si no cabe (superviviente.py lo saca de lo que mida el dibujo)
L = 48 if ALTO <= 47 else 56
PIES48 = (L // 2, L - 2)
BORDE = "#050202"   # el del contorno de Johnny


def pelar(im):
    """Quita PELAR vueltas de píxeles oscuros pegados a lo transparente (el contorno que pinta PixelLab)"""
    im = im.copy()
    a = im.load()
    W, H = im.size
    for _ in range(PELAR):
        quitar = [(x, y) for y in range(H) for x in range(W) if a[x, y][3] and max(a[x, y][:3]) < OSCURO and any(
            not (0 <= x + i < W and 0 <= y + j < H) or a[x + i, y + j][3] == 0 for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)))]
        for q in quitar:
            a[q] = (0, 0, 0, 0)
    return im


# lo que se reduce: que la figura quieta de frente (con su borde de 1 píxel arriba y abajo) mida ALTO
caja = pelar(Image.open(f"{DE}/rotaciones/south.png").convert("RGBA")).getbbox()
K = (ALTO - 2) / (caja[3] - caja[1])


def reducir(f, pies, lienzo, pies_lienzo):
    return reducida(pelar(f), pies, {"casilla": lienzo, "pies": list(pies_lienzo), "borde": BORDE, "k": K, "ensanche": ENSANCHE})


def frames(anim, d):
    carpeta = f"{DE}/{anim}/{d}"
    return [Image.open(f"{carpeta}/{n}").convert("RGBA") for n in sorted(os.listdir(carpeta))]


def donde_quieto(f0, rot):
    """Dónde quedan los pies del dibujo quieto en el lienzo de la animación (su fotograma 0 es el quieto)"""
    a, b = pelar(f0).getbbox(), pelar(rot).getbbox()
    return PIES160[0] + a[0] - b[0], PIES160[1] + a[3] - b[3]


shutil.rmtree(A, ignore_errors=True)
for c in ("rotations", "walk", "accion", "caido", "forzar", "cojear", "correr", "teclear", "hablar", "encogido", "morir", "quemarse"):
    os.makedirs(f"{A}/{c}")

rot160, rot48 = {}, {}
for d in VISTAS:
    rot160[d] = Image.open(f"{DE}/rotaciones/{d}.png").convert("RGBA")
    # los pies en (24, 47) del de 48: con el borde de debajo, la última fila con algo es la 46 (superviviente.py)
    rot48[d] = reducir(rot160[d], PIES160, L, PIES48)
    print(f"quieto {d:11s} caja {rot48[d].getbbox()}")


def guardar(carpeta, d, n, im):
    im.save(f"{A}/{carpeta}/{d}-{n}.png")
    if d in ESPEJO.values():
        for oeste, este in ESPEJO.items():
            if este == d:
                ImageOps.mirror(im).save(f"{A}/{carpeta}/{oeste}-{n}.png")


for d in VISTAS:
    guardar("rotations", d, "x", rot48[d])
    os.replace(f"{A}/rotations/{d}-x.png", f"{A}/rotations/{d}.png")
    for oeste, este in ESPEJO.items():
        if este == d:
            os.replace(f"{A}/rotations/{oeste}-x.png", f"{A}/rotations/{oeste}.png")

# andar, cojear y correr (modo esqueleto: no empiezan en el quieto): pies abajo y centrado por el primer fotograma,
# superviviente.py lo vuelve a colocar a la altura de los pies del quieto
for anim, carpeta in (("andar", "walk"), ("cojear", "cojear"), ("correr", "correr")):
    for d in VISTAS:
        if not os.path.isdir(f"{DE}/{anim}/{d}"):
            continue
        fs = frames(anim, d)
        assert len(fs) == 8, f"{anim} de {d} tiene {len(fs)} fotogramas, no 8"
        b0 = pelar(fs[0]).getbbox()
        pies = ((b0[0] + b0[2]) / 2, max(pelar(f).getbbox()[3] for f in fs))
        for n, f in enumerate(fs):
            guardar(carpeta, d, n, reducir(f, pies, L, PIES48))
        print(f"{anim:6s} {d:11s} 8 fotogramas")

# las de 9 fotogramas (el 0, el quieto): en un lienzo de 96 con el quieto en (24, 32), como las de superviviente.py
# (y las del científico de Velaria, 6 dic: teclear en el panel, gritar y encogerse de miedo, de frente y de espaldas)
for anim, carpeta, vistas in (("descarga", "accion", VISTAS), ("caida", "caido", ["south"]), ("cable", "forzar", ["south", "north"]),
                              ("teclear", "teclear", ["south", "north"]), ("hablar", "hablar", ["south", "north", "east"]),
                              ("encogido", "encogido", ["south", "north"]), ("quemarse", "quemarse", ["south", "east"])):
    for d in vistas:
        if not os.path.isdir(f"{DE}/{anim}/{d}"):
            print(f"(falta {anim}/{d})")
            continue
        fs = frames(anim, d)
        assert len(fs) == 9, f"{anim}/{d} tiene {len(fs)} fotogramas, no 9"
        pies = donde_quieto(fs[0], rot160[d])
        cuadro = Image.new("RGBA", (96, 96), (0, 0, 0, 0))
        cuadro.paste(rot48[d], (48 - PIES48[0], 78 - PIES48[1]))
        guardar(carpeta, d, 0, cuadro)
        for n in range(1, 9):
            guardar(carpeta, d, n, reducir(fs[n], pies, 96, (48, 78)))
        print(f"{anim:8s} {d:11s} 9 fotogramas, quieto en {pies} del lienzo {fs[0].size}")

# (6 dic, el dueño) y morir, del científico: de encogido a tendido en el suelo (solo south, de PixelLab con pixminimax, empezando
# en el último fotograma de encogido). Su fotograma 0 es ese encogido, no el quieto: los pies se ponen donde los del encogido,
# movidos lo que se movió el dibujo en el lienzo de PixelLab; y se guarda, como las demás, el quieto en el 0
if os.path.isdir(f"{DE}/morir/south"):
    fs, enc = frames("morir", "south"), frames("encogido", "south")
    assert len(fs) == 9, f"morir/south tiene {len(fs)} fotogramas, no 9"
    px, py = donde_quieto(enc[0], rot160["south"])
    a, b = pelar(fs[0]).getbbox(), pelar(enc[-1]).getbbox()
    pies = (px + a[0] - b[0], py + a[3] - b[3])
    cuadro = Image.new("RGBA", (96, 96), (0, 0, 0, 0))
    cuadro.paste(rot48["south"], (48 - PIES48[0], 78 - PIES48[1]))
    guardar("morir", "south", 0, cuadro)
    for n in range(1, 9):
        guardar("morir", "south", n, reducir(fs[n], pies, 96, (48, 78)))
    print(f"morir    south       9 fotogramas, pies en {pies} (como el encogido)")

# lo que no tiene (la farmacéutica no tiene acción; el ferretero no fuerza nada: su barricada pasa detrás de la puerta), fuera, que superviviente.py
# monta todo lo que encuentra
for c in ("walk", "accion", "caido", "forzar", "cojear", "correr", "teclear", "hablar", "encogido", "morir", "quemarse"):
    if not os.listdir(f"{A}/{c}"):
        os.rmdir(f"{A}/{c}")

# la descarga: el chispazo, en el fotograma que diga el dueño al verla (de 1 a 8); si no, superviviente.py lo busca
if os.path.exists(f"{DE}/superviviente.json"):
    shutil.copy(f"{DE}/superviviente.json", f"{A}/superviviente.json")
print("listo:", A, "· escala", round(K, 4))
