"""El borde de los zombis, más limpio (22 dic, el dueño: el durmiente científico tenía «mucho borde negro»). La línea negra de
fuera se queda; lo que se aclara es la segunda fila, casi negra también, que la hacía parecer doble, y el pantalón, que se juntaba
con ella. Lo usa hoja_112.py sobre cada dibujo ya terminado, si la ficha (hoja.json) trae:

  "borde_suave": {"oscuro": 62, "mezcla": 0.66, "pantalon": {"sube": [15, 17, 24], "por": 1.25, "largo": 9, "minimo": 16}}

  - "oscuro": la luz (0-255) por debajo de la que un píxel cuenta como negro.
  - "mezcla": la segunda fila pasa al color claro de al lado (bata, piel), a esta parte de su luz.
  - "pantalon" (si está): la mancha oscura y sin color de al menos "minimo" píxeles sube "por" veces más "sube". Solo hasta
    "largo" píxeles de la bata, contados por dentro del cuerpo: lo que queda más lejos son los zapatos, y así vale igual de pie,
    a mitad de un paso o tumbado.
"""
LADOS = ((1, 0), (-1, 0), (0, 1), (0, -1))
ALREDEDOR = [(u, v) for u in (-1, 0, 1) for v in (-1, 0, 1) if u or v]


def luz(c):
    return 0.299 * c[0] + 0.587 * c[1] + 0.114 * c[2]


def sin_color(c):
    return max(c[:3]) - min(c[:3]) < 22


def pintar(f, ficha):
    oscuro, mezcla = ficha.get("oscuro", 62), ficha.get("mezcla", 0.66)
    p = f.load()
    cuerpo = {(x, y): p[x, y] for y in range(f.height) for x in range(f.width) if p[x, y][3] > 127}
    linea = {(x, y) for x, y in cuerpo if any((x + u, y + v) not in cuerpo for u, v in LADOS)}
    dentro = {q: c for q, c in cuerpo.items() if q not in linea}
    nuevo = {}
    for (x, y), c in dentro.items():
        if luz(c) >= oscuro or not any((x + u, y + v) in linea for u, v in LADOS):
            continue
        claros = [dentro[(x + u, y + v)] for u, v in ALREDEDOR if (x + u, y + v) in dentro and luz(dentro[(x + u, y + v)]) >= oscuro]
        if claros:
            nuevo[(x, y)] = tuple(int(max(c[i], sum(k[i] for k in claros) / len(claros) * mezcla)) for i in range(3)) + (255,)
    pantalon = ficha.get("pantalon")
    if pantalon:
        for q in tela(dentro, nuevo, oscuro, pantalon):
            nuevo[q] = tuple(min(255, int(k * pantalon["por"] + s)) for k, s in zip(dentro[q][:3], pantalon["sube"])) + (255,)
    for q, c in nuevo.items():
        p[q] = c
    return f


def es_pelo(q, oscuros):
    """El pelo es pardo, pero tiene mechones casi grises, como el pantalón: se mira si alrededor hay pardo"""
    x, y = q
    cerca = [oscuros[(x + u, y + v)] for u in range(-3, 4) for v in range(-3, 4) if (x + u, y + v) in oscuros]
    return sum(c[0] - c[2] > 6 for c in cerca) > 0.2 * len(cerca)


def grupos(resto):
    """Las manchas de píxeles que se tocan"""
    resto, salen = set(resto), []
    while resto:
        grupo, cola = set(), [resto.pop()]
        while cola:
            x, y = cola.pop()
            grupo.add((x, y))
            for u, v in ALREDEDOR:
                if (x + u, y + v) in resto:
                    resto.remove((x + u, y + v))
                    cola.append((x + u, y + v))
        salen.append(grupo)
    return salen


def tela(dentro, nuevo, oscuro, pantalon):
    """Los píxeles del pantalón: las manchas oscuras y sin color que tocan la bata, hasta "largo" píxeles de ella"""
    oscuros = {q: c for q, c in dentro.items() if luz(c) < oscuro}
    bata = {q for g in grupos(q for q, c in dentro.items() if q not in oscuros and c[1] - c[2] < 30) if len(g) >= 6 for q in g}
    elegidos = set()
    for grupo in grupos(q for q, c in oscuros.items() if q not in nuevo and sin_color(c) and not es_pelo(q, oscuros)):
        if len(grupo) < pantalon["minimo"]:
            continue
        # (entre la bata y el pantalón puede quedar un píxel de la segunda fila, ya aclarado: por eso se mira a dos)
        fila = {(x, y) for x, y in grupo if any((x + u, y + v) in bata for u in range(-2, 3) for v in range(-2, 3))}
        vistos = set(fila)
        for _ in range(pantalon["largo"] - 1):
            fila = {(x + u, y + v) for x, y in fila for u, v in ALREDEDOR if (x + u, y + v) in grupo} - vistos
            vistos |= fila
        elegidos |= vistos
    return elegidos
