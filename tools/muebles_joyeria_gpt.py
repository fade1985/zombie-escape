# Los muebles de la sala de venta de la joyería (29 nov, el dueño; de GPT, desde fotos suyas de joyerías: vitrinas de cristal con
# perfiles de aluminio y fondo de madera clara, mostrador de madera, todo saqueado: cristales rotos, sangre y polvo): 9 imágenes sobre
# negro puro (assets/sources/centro/joyeria-<nombre>-gpt.webp) reducidas a sprite de escala 1 MEZCLANDO colores (LANCZOS, alfa
# premultiplicado, «como los muebles») y pixeladas (cada píxel, un cuadrado de 2 × 2), como los del restaurante
# (tools/muebles_restaurante_gpt.py, de donde sale esta):
#   vitrina-alta, vitrina-collares, torre-relojes -> joyavitrinaalta, joyavitrinacollares, joyatorre: las altas, contra la pared
#   vitrina-baja              -> joyavitrinabaja: la de cristal en isla (y desde el 1 dic, doce iguales pero distintas, una para cada
#                                sitio: vitrina-baja-1 a 12 -> joyavitrinabaja1 a 12)
#   mostrador, mostrador-dentro -> joyamostrador, joyamostradordentro: el mostrador con la caja, desde el cliente y desde el dependiente
#   hornacina, cuadro         -> joyahornacina, joyacuadro: no son muebles, van colgados en la pared (mapa.gd, PANELES_TIENDA)
#   vitrina-alta-2 a 6, vitrina-collares-2 y 3, torre-relojes-2 a 4 -> joyavitrinaalta2..., joyavitrinacollares2..., joyatorre2...:
#                                (1 dic) las altas, iguales pero distintas, para que no se repitan en la misma pared
#   cuadro-2                  -> joyacuadro2: el otro cuadro (1 dic, la mano con el anillo), para que los dos de la inversa sean distintos
#   alfombra                  -> joyaalfombra: la alfombra persa, en el suelo
# Y los de la cámara acorazada (30 nov, el dueño; de GPT, desde fotos suyas de cámaras de bancos):
#   estanteria-lingotes, estanteria-lingotes-vacia -> joyalingotes, joyalingotesvacia: la estantería de lingotes, medio saqueada y casi vacía
#   pale-lingotes, bloque-cajas, caja-suelo -> joyapale, joyabloque, joyacaja: el palé de lingotes, el bloque de cajas de seguridad en isla
#     y una caja arrancada en el suelo
#   estanteria-lingotes-2 a 6 -> joyalingotes2 a 6: (1 dic) la estantería, igual pero distinta (oro y plata, monedas, cofres, billetes,
#     una balda doblada), para que no se repita en la cámara
#   bloque-cajas-1 a 7        -> joyabloque1 a 7: (1 dic) el bloque de cajas, igual pero distinto (casi intacto, la fila de arriba
#     reventada, joyas, a tiros, la palanca clavada, con soplete, papeles y billetes), para que los ocho de la cámara sean distintos
#   pale-lingotes-1 a 4       -> joyapale1 a 4: (1 dic) el palé, igual pero distinto (casi lleno, oro y plata, casi vacío y roto,
#     envuelto en plástico rajado), uno en cada esquina de la cámara
# Y los de la trastienda, el almacén de la joyería (1 dic, el dueño; de GPT, con los de los almacenes de la electrónica y la farmacia
# de referencia, iguales pero distintos):
#   estanteria-almacen-1 a 4  -> joyabalda1 a 4: la estantería metálica con joyeros y cajas de relojes, bandejas de anillos y collares,
#     cajitas de regalo y bolsitas, y la saqueada
#   pale-almacen-1 a 3        -> joyapalet1 a 3: el palé con cajas precintadas y film rajado, con cofres de madera, y medio saqueado
#   cajas-almacen-1 a 3       -> joyacajas1 a 3: el montón de cajas con joyeros, con estuches encima, y reventado con collares
#   carretilla-almacen        -> joyacarretilla: la carretilla azul con una caja fuerte pequeña y un joyero
#   py tools/muebles_joyeria_gpt.py [tipo ...]   (y luego Godot --headless --path . --import)
import json
import sys
from collections import deque
from PIL import Image

# (imagen, tipo, largo): el largo en el juego, en unidades (escala 1: un píxel por unidad; una casilla, 32); el alto sale de la
# proporción. Las sillas de las mesas, del mismo tamaño en las tres (unas 44 unidades de ancho), y la rota, a la misma escala que la entera
MUEBLES = [("vitrina-alta", "joyavitrinaalta", 72), ("vitrina-collares", "joyavitrinacollares", 72), ("torre-relojes", "joyatorre", 44),
           ("vitrina-baja", "joyavitrinabaja", 96), ("mostrador", "joyamostrador", 192), ("mostrador-dentro", "joyamostradordentro", 192),
           ("hornacina", "joyahornacina", 44), ("cuadro", "joyacuadro", 40), ("cuadro-2", "joyacuadro2", 40), ("alfombra", "joyaalfombra", 176),
           ("estanteria-lingotes", "joyalingotes", 96), ("estanteria-lingotes-vacia", "joyalingotesvacia", 96),
           ("pale-lingotes", "joyapale", 60), ("bloque-cajas", "joyabloque", 128), ("caja-suelo", "joyacaja", 44)] +           [(f"vitrina-baja-{n}", f"joyavitrinabaja{n}", 96) for n in range(1, 13)] +           [(f"vitrina-alta-{n}", f"joyavitrinaalta{n}", 72) for n in range(2, 7)] +           [(f"vitrina-collares-{n}", f"joyavitrinacollares{n}", 72) for n in range(2, 4)] +           [(f"torre-relojes-{n}", f"joyatorre{n}", 44) for n in range(2, 5)] +           [(f"estanteria-lingotes-{n}", f"joyalingotes{n}", 96) for n in range(2, 7)] +           [(f"bloque-cajas-{n}", f"joyabloque{n}", 128) for n in range(1, 8)] +           [(f"pale-lingotes-{n}", f"joyapale{n}", 60) for n in range(1, 5)] +            [(f"estanteria-almacen-{n}", f"joyabalda{n}", 88) for n in range(1, 5)] +            [(f"pale-almacen-{n}", f"joyapalet{n}", 64) for n in range(1, 4)] +            [(f"cajas-almacen-{n}", f"joyacajas{n}", 64) for n in range(1, 4)] + [("carretilla-almacen", "joyacarretilla", 40)]
# los huecos negros entre las baldas y entre los tubos de la carretilla, transparentes (como los de la electrónica)
CON_HUECOS = {"joyabalda1", "joyabalda2", "joyabalda3", "joyabalda4", "joyacarretilla"}
HUECO_MIN = 1000
# lo oscuro que tiene que ser un hueco para quitarlo (en la saqueada, el fondo entre baldas no es negro puro del todo)
HUECO_OSCURO = {"joyabalda4": 30}
# lo más altos que pueden ser (contra la pared de arriba: lo que pase de 136 se sale por encima de la pared)
ALTO_MAX = {"joyabalda1": 136, "joyabalda2": 136, "joyabalda3": 136, "joyabalda4": 136, "joyavitrinaalta": 136, "joyavitrinacollares": 136, "joyatorre": 136, "joyalingotes": 136, "joyalingotesvacia": 136}
ALTO_MAX.update({f"joyavitrinaalta{n}": 136 for n in range(2, 7)} | {f"joyavitrinacollares{n}": 136 for n in range(2, 4)} |
                {f"joyatorre{n}": 136 for n in range(2, 5)} | {f"joyalingotes{n}": 136 for n in range(2, 7)})
# las altas distintas (1 dic), al tamaño justo de la primera de su tipo (mueble-joyavitrinaalta.png, 68 x 136, y mueble-joyatorre.png, 44 x 128)
MISMO_TAMANO = {f"joyavitrinaalta{n}": (68, 136) for n in range(2, 7)} | {f"joyavitrinacollares{n}": (68, 136) for n in range(2, 4)} |                {f"joyatorre{n}": (44, 128) for n in range(2, 5)} |                {f"joyalingotes{n}": (96, 136) for n in range(2, 7)}
# el fondo: lo que se llega desde el borde más oscuro que esto (la hornacina lleva un halo de luz alrededor, que se quita)
FONDO = {"joyahornacina": 70}
# lo grande que es cada píxel del dibujo (como los muebles de la tienda de ropa: 2, el mismo detalle que el resto del juego)
PIXEL = 2


def quitar_fondo(im, oscuro=8):
    """El negro puro que se llega desde el borde, transparente."""
    px = im.load()
    w, h = im.size
    hecho = bytearray(w * h)
    cola = deque([(x, y) for x in range(w) for y in (0, h - 1)] + [(x, y) for y in range(h) for x in (0, w - 1)])
    while cola:
        x, y = cola.popleft()
        if x < 0 or y < 0 or x >= w or y >= h or hecho[y * w + x] or max(px[x, y][:3]) >= oscuro:
            continue
        hecho[y * w + x] = 1
        cola.extend(((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)))
    for y in range(h):
        for x in range(w):
            if hecho[y * w + x]:
                px[x, y] = (0, 0, 0, 0)
    return im


def quitar_huecos(im, oscuro=8):
    """Los huecos cerrados de negro puro de más de HUECO_MIN píxeles, transparentes."""
    px = im.load()
    w, h = im.size
    visto = bytearray(w * h)
    for y0 in range(h):
        for x0 in range(w):
            if visto[y0 * w + x0] or px[x0, y0][3] == 0 or max(px[x0, y0][:3]) >= oscuro:
                continue
            visto[y0 * w + x0] = 1
            cola = deque([(x0, y0)])
            hueco = []
            while cola:
                x, y = cola.popleft()
                hueco.append((x, y))
                for a, b in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                    if 0 <= a < w and 0 <= b < h and not visto[b * w + a] and px[a, b][3] and max(px[a, b][:3]) < oscuro:
                        visto[b * w + a] = 1
                        cola.append((a, b))
            if len(hueco) > HUECO_MIN:
                for x, y in hueco:
                    px[x, y] = (0, 0, 0, 0)
    return im


solo = set(sys.argv[1:])   # py tools/muebles_joyeria_gpt.py [tipo ...]: solo esos
for origen, tipo, largo in MUEBLES:
    if solo and tipo not in solo:
        continue
    im = quitar_fondo(Image.open(f"assets/sources/centro/joyeria-{origen}-gpt.webp").convert("RGBA"), FONDO.get(tipo, 8))
    if tipo in CON_HUECOS:
        im = quitar_huecos(im, HUECO_OSCURO.get(tipo, 8))
    im = im.crop(im.getbbox())
    alto = round(largo * im.height / im.width)
    if tipo in ALTO_MAX and alto > ALTO_MAX[tipo]:   # más alto de la cuenta: se estrecha para que quepa
        largo, alto = round(largo * ALTO_MAX[tipo] / alto), ALTO_MAX[tipo]
    if tipo in MISMO_TAMANO:   # las altas distintas, del mismo tamaño que la primera de su tipo (para que no se vean más bajas)
        largo, alto = MISMO_TAMANO[tipo]
    # se reduce a la mitad mezclando colores y se vuelve a doblar sin mezclar: cada píxel, un cuadrado de PIXEL x PIXEL
    peq = (max(1, round(largo / PIXEL)), max(1, round(alto / PIXEL)))
    s = im.convert("RGBa").resize(peq, Image.LANCZOS).convert("RGBA")
    s.putalpha(s.split()[3].point(lambda v: 255 if v > 110 else 0))
    s = s.resize((peq[0] * PIXEL, peq[1] * PIXEL), Image.NEAREST)
    ancho, alto = s.size
    ruta = f"assets/sprites/mueble-{tipo}.png"
    s.save(ruta)
    with open(ruta.replace(".png", ".json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump({"cell": [ancho, alto], "pivot": [ancho // 2, alto], "scale": 1,
                   "anims": {"idle": {"fps": 1, "dirs": {"south": {"row": 0, "frames": 1}}}}}, f, indent=2)
        f.write("\n")
    print(f"{tipo}: {ancho}x{alto} (de {im.width}x{im.height})")
