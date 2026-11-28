# Los muebles del comedor del restaurante (28 nov, el dueño; de GPT, desde una foto suya: madera clara, cuero coñac y verde salvia):
# 14 imágenes sobre negro puro (assets/sources/centro/restaurante-<nombre>-gpt.webp) reducidas a sprite de escala 1 MEZCLANDO colores
# (LANCZOS, alfa premultiplicado, «como los muebles»: sale de tools/muebles_supermercado_gpt.py) y pixeladas como los de la sala de venta
# de la tienda de ropa (tools/venta_ropa_gpt.py: cada píxel, un cuadrado de 2 × 2, el mismo detalle que el resto del juego):
#   mesa-dos, mesa-dos-rota   -> comedormesa2, comedormesa2rota: la mesa para dos con sus sillas (y la misma, volcada, con la maceta rota)
#   mesa-cuatro               -> comedormesa4: la del mantel, con cuatro sillas de mimbre verdes
#   banco                     -> comedorbanco: el banco corrido de cuero coñac, para contra la pared
#   barra, barra-dentro       -> comedorbarra, comedorbarradentro: la barra, vista desde el cliente y desde el camarero (como las cajas del súper)
#   botellero                 -> comedorbotellero: el mueble de las botellas, detrás de la barra
#   taburete, jardinera, atril, aparador -> comedortaburete, comedorjardinera, comedoratril, comedoraparador
#   aplique, cuadro, espejo, cartel-wc -> comedoraplique, comedorcuadro, comedorespejo, comedorcartelwc (el cartel de los baños, 28 nov):
#     no son muebles, van colgados en la pared de arriba (mapa.gd,
#     PANELES_TIENDA). El cuadro viene torcido a propósito
# Y los de la cocina (29 nov, el dueño; de GPT, desde cuatro fotos suyas: todo de acero inoxidable cepillado, con grasa, hollín y sangre),
# 11 imágenes más (restaurante-cocina-<nombre>-gpt.webp):
#   cocina-fogones, cocina-freidora -> cocinafogones, cocinafreidora: la cocina de seis fuegos con su horno y la freidora doble (apagadas:
#     el fuego lo pone el juego, Peligros.FUEGO)
#   cocina-mesa, cocina-isla, cocina-fregadero -> cocinamesa, cocinaisla, cocinafregadero: la mesa de trabajo, la isla central y el fregadero
#   cocina-estanteria, cocina-nevera, cocina-horno, cocina-cubo -> cocinaestanteria, cocinanevera, cocinahorno, cocinacubo: la estantería
#     de ollas, la nevera de dos puertas, el horno de convección y el cubo de basura
#   cocina-campana, cocina-utensilios -> cocinacampana, cocinautensilios: la campana y la barra de cacharros, colgadas en la pared
#   py tools/muebles_restaurante_gpt.py [tipo ...]   (y luego Godot --headless --path . --import)
import json
import sys
from collections import deque
from PIL import Image

# (imagen, tipo, largo): el largo en el juego, en unidades (escala 1: un píxel por unidad; una casilla, 32); el alto sale de la
# proporción. Las sillas de las mesas, del mismo tamaño en las tres (unas 44 unidades de ancho), y la rota, a la misma escala que la entera
MUEBLES = [("mesa-dos", "comedormesa2", 72), ("mesa-dos-rota", "comedormesa2rota", 113), ("mesa-cuatro", "comedormesa4", 148),
           ("banco", "comedorbanco", 176), ("barra", "comedorbarra", 256), ("barra-dentro", "comedorbarradentro", 256),
           ("botellero", "comedorbotellero", 96), ("taburete", "comedortaburete", 28), ("jardinera", "comedorjardinera", 144),
           ("atril", "comedoratril", 40), ("aparador", "comedoraparador", 112),
           ("aplique", "comedoraplique", 24), ("cuadro", "comedorcuadro", 64), ("espejo", "comedorespejo", 34),
           ("cartel-wc", "comedorcartelwc", 40),
           ("cocina-fogones", "cocinafogones", 112), ("cocina-freidora", "cocinafreidora", 64), ("cocina-mesa", "cocinamesa", 104),
           ("cocina-isla", "cocinaisla", 176), ("cocina-fregadero", "cocinafregadero", 128),
           ("cocina-estanteria", "cocinaestanteria", 80), ("cocina-nevera", "cocinanevera", 80), ("cocina-horno", "cocinahorno", 72),
           ("cocina-cubo", "cocinacubo", 48), ("cocina-campana", "cocinacampana", 160), ("cocina-utensilios", "cocinautensilios", 160)]
# los que llevan huecos cerrados de negro puro que han de verse transparentes (entre las patas del taburete, entre las sillas y la
# mesa): se quitan los de más de HUECO_MIN píxeles de GPT (los pequeños son sombras del dibujo)
CON_HUECOS = {"comedortaburete", "comedormesa2", "comedormesa2rota", "comedormesa4",
              "cocinamesa", "cocinafregadero", "cocinaestanteria", "cocinahorno", "cocinautensilios"}   # (y en la cocina, entre las patas y las baldas)
HUECO_MIN = 1000
# lo más altos que pueden ser (el botellero, contra la pared de arriba: lo que pase de 136 se sale por encima de la pared)
ALTO_MAX = {"comedorbotellero": 136}
# lo grande que es cada píxel del dibujo (como los muebles de la tienda de ropa: 2, el mismo detalle que el resto del juego)
PIXEL = 2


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


def quitar_huecos(im):
    """Los huecos cerrados de negro puro de más de HUECO_MIN píxeles, transparentes."""
    px = im.load()
    w, h = im.size
    visto = bytearray(w * h)
    for y0 in range(h):
        for x0 in range(w):
            if visto[y0 * w + x0] or px[x0, y0][3] == 0 or max(px[x0, y0][:3]) >= 8:
                continue
            visto[y0 * w + x0] = 1
            cola = deque([(x0, y0)])
            hueco = []
            while cola:
                x, y = cola.popleft()
                hueco.append((x, y))
                for a, b in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                    if 0 <= a < w and 0 <= b < h and not visto[b * w + a] and px[a, b][3] and max(px[a, b][:3]) < 8:
                        visto[b * w + a] = 1
                        cola.append((a, b))
            if len(hueco) > HUECO_MIN:
                for x, y in hueco:
                    px[x, y] = (0, 0, 0, 0)
    return im


solo = set(sys.argv[1:])   # py tools/muebles_restaurante_gpt.py [tipo ...]: solo esos
for origen, tipo, largo in MUEBLES:
    if solo and tipo not in solo:
        continue
    im = quitar_fondo(Image.open(f"assets/sources/centro/restaurante-{origen}-gpt.webp").convert("RGBA"))
    if tipo in CON_HUECOS:
        im = quitar_huecos(im)
    im = im.crop(im.getbbox())
    alto = round(largo * im.height / im.width)
    if tipo in ALTO_MAX and alto > ALTO_MAX[tipo]:   # más alto de la cuenta: se estrecha para que quepa
        largo, alto = round(largo * ALTO_MAX[tipo] / alto), ALTO_MAX[tipo]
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
