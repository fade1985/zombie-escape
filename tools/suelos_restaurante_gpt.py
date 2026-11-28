# El suelo y la pared del comedor del restaurante, destrozados (28 nov, el dueño; de GPT, a partir de una foto suya de una terraza:
# tarima de madera marrón oscura rojiza y pared de yeso melocotón con rodapié blanco). Tres suelos y tres paredes, que en el comedor se
# mezclan a trozos (mapa.gd, MEZCLA_TIENDA):
#   assets/sources/suelos/comedor-restaurante-suelo-destrozado<N>-gpt.webp → assets/sprites/suelo-comedor-restaurante-d<N>.png (128 × 128)
#   assets/sources/suelos/comedor-restaurante-pared-destrozada<N>-gpt.webp → assets/sprites/pared-comedor-restaurante-d<N>.png (48 × 48)
# El suelo, como la tarima de la tienda de ropa (tools/ropa_gpt.py): 16 filas de tablas de 8 píxeles (1 de junta y 7 de madera), cada
# trozo de tabla reducido por dentro con LANCZOS («como los muebles») y las juntas pintadas aparte, de un píxel, así salen rectas y
# empalman. La pared, como la del súper (tools/suelos_supermercado_gpt.py): entera a 48 × 48, con la última fila más oscura. A los tres
# de cada uno se les iguala la mancha de luz de fondo, para que al mezclarse no se vean los cuadros.
#   py tools/suelos_restaurante_gpt.py   (y luego Godot --headless --path . --import)
import json
import numpy as np
from PIL import Image, ImageFilter

FILAS = 16   # las filas de tablas de la imagen de GPT (de izquierda a derecha)
TAM = 128    # el suelo: 128 × 128 (cada fila, 8 píxeles: 1 de junta y 7 de madera)


def guardar(im, nombre):
    im.save(f'assets/sprites/{nombre}.png')
    meta = {'cell': [im.width, im.height], 'pivot': [0, 0], 'scale': 1, 'suavizar': 0,
            'anims': {'idle': {'fps': 1, 'dirs': {'south': {'row': 0, 'frames': 1}}}}}
    with open(f'assets/sprites/{nombre}.json', 'w', encoding='utf-8') as f:
        json.dump(meta, f, indent=2)
    print(f'{nombre}: {im.width}x{im.height}')


def reducir(im, caja, ancho, alto):
    # mezclando colores con LANCZOS, de la caja (x0, y0, x1, y1, en píxeles de la imagen, con decimales)
    return np.asarray(im.resize((ancho, alto), Image.LANCZOS, box=caja)).astype(float)


def juntas_cortas(col):
    # las columnas de una fila más oscuras que la madera de a su lado (a 6 píxeles): así una quemadura o una mancha grande no se
    # toman por juntas
    n = len(col)
    return [x for x in range(n) if col[x] < min(col[(x - 6) % n], col[(x + 6) % n]) - 20]


def a_las_juntas(a):
    # GPT no deja las juntas largas justo en los múltiplos de H / 16: se busca el desfase en el que caen las filas más oscuras y se
    # corre la imagen para que la junta quede arriba de cada fila
    H = a.shape[0]
    alto = H / FILAS
    luz = a.mean(axis=(1, 2))
    mejor = min(range(int(alto)), key=lambda d: sum(luz[int(round(d + f * alto)) % H] for f in range(FILAS)))
    return np.roll(a, -mejor, axis=0)


def suelo(origen):
    a = a_las_juntas(np.asarray(Image.open(origen).convert('RGB')).astype(float))
    H, W = a.shape[:2]
    alto = H / FILAS
    tres = Image.fromarray(np.tile(a, (1, 3, 1)).astype(np.uint8))   # repetida a los lados: los trozos que dan la vuelta
    luz = a.mean(axis=2)
    out = np.zeros((TAM, TAM, 3))
    juntas = []   # los píxeles de las juntas, para su color
    cortes_de = []
    for f in range(FILAS):
        y0, y1 = f * alto, (f + 1) * alto
        juntas.append(a[int(y0):int(y0) + 2].reshape(-1, 3))   # la junta larga, arriba de la fila
        cortes = juntas_cortas(luz[int(y0) + 6:int(y1) - 4].mean(axis=0))
        cortes_de.append(cortes)
        grupos = []   # (cada junta son 2 o 3 columnas seguidas: su medio)
        for x in cortes:
            if grupos and x - grupos[-1][-1] <= 2:
                grupos[-1].append(x)
            else:
                grupos.append([x])
        if not grupos:   # una fila sin juntas cortas: toda una tabla
            out[1 + f * 8:8 + f * 8] = reducir(tres, (W, y0 + 3, 2 * W, y1 - 1), TAM, 7)
            continue
        xs = [sum(g) / len(g) for g in grupos]
        for g in grupos:
            juntas.append(a[int(y0) + 6:int(y1) - 4, g[0]:g[-1] + 1].reshape(-1, 3))
        destino = [round(x * TAM / W) % TAM for x in xs]
        fila = 1 + f * 8   # la primera de madera (la de encima es la junta)
        # cada tabla, de una junta a la siguiente (la última da la vuelta por el borde)
        for i in range(len(xs)):
            xa, xb = xs[i], xs[(i + 1) % len(xs)] + (W if i == len(xs) - 1 else 0)
            da, db = destino[i], destino[(i + 1) % len(xs)] + (TAM if i == len(xs) - 1 else 0)
            ancho = db - da - 1
            if ancho <= 0:
                continue
            trozo = reducir(tres, (W + xa + 2, y0 + 3, W + xb - 2, y1 - 1), ancho, 7)
            for k in range(ancho):
                out[fila:fila + 7, (da + 1 + k) % TAM] = trozo[:, k]
    color_junta = np.median(np.concatenate(juntas), axis=0)
    for f in range(FILAS):
        out[f * 8] = color_junta
        for x in cortes_de[f]:
            out[1 + f * 8:8 + f * 8, round(x * TAM / W) % TAM] = color_junta
    return Image.fromarray(np.clip(out, 0, 255).astype(np.uint8))


def _borroso(im, r):
    w, h = im.size
    m = Image.new('RGB', (w * 3, h * 3))   # rodeado de copias de sí mismo, para que los bordes no salgan raros
    for i in range(3):
        for j in range(3):
            m.paste(im, (i * w, j * h))
    return m.filter(ImageFilter.GaussianBlur(r)).crop((w, h, 2 * w, 2 * h))


def _igualar(ims, r, k, centro, solo_lados):
    # (solo lo claro u oscuro, no el color, como en la farmacia y el súper: las manchas grandes y la sangre dejarían un halo de otro color)
    bs = [np.asarray(_borroso(im, r)).astype(float) for im in ims]
    h, w = bs[0].shape[:2]
    fondo = np.mean(bs, axis=0).mean(axis=1, keepdims=True) if solo_lados else np.mean(bs, axis=(0, 1, 2))
    x = np.arange(w)[None, :]; y = np.arange(h)[:, None]
    d = np.minimum(x, w - 1 - x) + 0 * y if solo_lados else np.minimum(np.minimum(x, w - 1 - x), np.minimum(y, h - 1 - y))
    a = np.where(d <= 1, 1.0, np.maximum(centro, 1.0 - (1.0 - centro) * (d - 1) / k))[..., None]
    dif = [(b - fondo).mean(axis=-1, keepdims=True) for b in bs]
    return [Image.fromarray(np.clip(np.round(np.asarray(im).astype(float) - a * d), 0, 255).astype(np.uint8)) for im, d in zip(ims, dif)]


BALDOSAS = 8        # la cocina: baldosas por lado, en la imagen de GPT y en el suelo
LADO = 16           # cada baldosa en el suelo: 1 píxel de junta y 15 de baldosa
MEDIA_JUNTA = 5.0   # media junta en la imagen de GPT (la junta, centrada en cada múltiplo de 1254 / 8), en píxeles


def suelo_baldosas(origen, BALDOSAS=BALDOSAS, LADO=LADO, MEDIA_JUNTA=MEDIA_JUNTA):
    # como el de la sala de venta del súper (tools/suelos_supermercado_gpt.py): cada baldosa reducida por dentro y las juntas aparte
    # (también la pared de azulejos: 6 × 6 de 8 píxeles, con la junta más ancha: sus azulejos llevan el canto biselado y oscuro, que
    # dentro del azulejo reducido salía como otra raya)
    im = Image.open(origen).convert('RGB')
    paso = im.width / BALDOSAS
    # la imagen rodeada de copias de sí misma, para poder coger la junta del borde entera (media a cada lado)
    m = Image.new('RGB', (im.width * 3, im.height * 3))
    for i in range(3):
        for j in range(3):
            m.paste(im, (i * im.width, j * im.height))
    o = im.width
    sal = Image.new('RGB', (BALDOSAS * LADO, BALDOSAS * LADO))
    for by in range(BALDOSAS):
        for bx in range(BALDOSAS):
            x0, y0 = o + bx * paso, o + by * paso   # el centro de la junta de la izquierda y de la de arriba
            x1, y1 = x0 + paso, y0 + paso
            dentro = (x0 + MEDIA_JUNTA, y0 + MEDIA_JUNTA, x1 - MEDIA_JUNTA, y1 - MEDIA_JUNTA)
            sal.paste(m.resize((LADO - 1, LADO - 1), Image.LANCZOS, box=dentro), (bx * LADO + 1, by * LADO + 1))
            # la junta de arriba, la de la izquierda y su cruce
            sal.paste(m.resize((LADO - 1, 1), Image.LANCZOS, box=(dentro[0], y0 - MEDIA_JUNTA, dentro[2], y0 + MEDIA_JUNTA)),
                      (bx * LADO + 1, by * LADO))
            sal.paste(m.resize((1, LADO - 1), Image.LANCZOS, box=(x0 - MEDIA_JUNTA, dentro[1], x0 + MEDIA_JUNTA, dentro[3])),
                      (bx * LADO, by * LADO + 1))
            sal.paste(m.resize((1, 1), Image.LANCZOS, box=(x0 - MEDIA_JUNTA, y0 - MEDIA_JUNTA, x0 + MEDIA_JUNTA, y0 + MEDIA_JUNTA)),
                      (bx * LADO, by * LADO))
    return sal


# el comedor (28 nov): tarima y yeso melocotón
suelos = [suelo(f'assets/sources/suelos/comedor-restaurante-suelo-destrozado{i}-gpt.webp') for i in (1, 2, 3)]
paredes = [Image.open(f'assets/sources/suelos/comedor-restaurante-pared-destrozada{i}-gpt.webp').convert('RGB').resize((48, 48), Image.LANCZOS)
           for i in (1, 2, 3)]
for i, s, p in zip((1, 2, 3), _igualar(suelos, 10, 28, 0.45, False), _igualar(paredes, 5, 12, 0.45, True)):
    guardar(s, f'suelo-comedor-restaurante-d{i}')
    for x in range(48):   # la última fila, más oscura, como las de las otras paredes
        p.putpixel((x, 47), tuple(int(v * 0.68) for v in p.getpixel((x, 47))))
    guardar(p, f'pared-comedor-restaurante-d{i}')

# y su cocina (28 nov, el dueño; de una foto suya de una cocina de restaurante: baldosa crema antideslizante con junta gris y azulejo
# blanco brillante): el suelo, 8 × 8 baldosas como el del súper; la pared, 6 × 6 azulejos de 8 píxeles, reducidos igual, azulejo a
# azulejo con las juntas aparte (reducida entera, como la del aseo, las juntas gruesas de GPT salían borrosas y dobles)
#   assets/sources/suelos/cocina-restaurante-suelo-destrozado<N>-gpt.webp → assets/sprites/suelo-cocina-restaurante-d<N>.png
#   assets/sources/suelos/cocina-restaurante-pared-destrozada<N>-gpt.webp → assets/sprites/pared-cocina-restaurante-d<N>.png
suelos = [suelo_baldosas(f'assets/sources/suelos/cocina-restaurante-suelo-destrozado{i}-gpt.webp') for i in (1, 2, 3)]
paredes = [suelo_baldosas(f'assets/sources/suelos/cocina-restaurante-pared-destrozada{i}-gpt.webp', 6, 8, 24.0) for i in (1, 2, 3)]
for i, s, p in zip((1, 2, 3), _igualar(suelos, 10, 28, 0.45, False), _igualar(paredes, 5, 12, 0.45, True)):
    guardar(s, f'suelo-cocina-restaurante-d{i}')
    for x in range(48):   # la última fila, más oscura, como las de las otras paredes
        p.putpixel((x, 47), tuple(int(v * 0.68) for v in p.getpixel((x, 47))))
    guardar(p, f'pared-cocina-restaurante-d{i}')
