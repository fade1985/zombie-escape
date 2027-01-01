"""Los ojos morados del mutágeno (el dueño, 1 ene), como los del militar, para los durmientes de 48 px: el vecino, la vecina y el policía.
Lo usan sus herramientas (durmiente_<quien>_48.py) al guardar cada fotograma. En el juego lucen a oscuras: los reconoce por el
color scripts/zombis/zombi_ojos.gd (con ojos_mutageno.gdshader)."""
VIVO = (190, 110, 255, 255)   # el brillo del mutágeno en los tanques
IRIS = (122, 40, 205, 255)    # y su parte más honda


def ojos(f, d, muerte=False):
    """Cada ojo es un píxel blanco con la pupila negra al lado: el blanco, del morado vivo, y la pupila, del hondo.
    Solo en la cabeza: arriba del dibujo si está de pie; si está tumbado, en el lado hacia el que cae (al revés de adonde mira)."""
    p = f.load()
    caja = f.getbbox()
    if not caja or (d.startswith('north') and not muerte) or d == 'north':   # (de espaldas no se le ven)
        return f
    x0, y0, x1, y1 = caja
    tumbado = muerte and y1 - y0 <= 34 and d not in ('south', 'north')
    oeste = d.endswith('west')
    ve = lambda x, y: p[x, y] if 0 <= x < f.width and 0 <= y < f.height else (0, 0, 0, 0)
    piel = lambda c: c[3] > 127 and c[1] >= 75 and c[1] > c[0] + 15 and c[1] > c[2] + 15
    negro = lambda c: c[3] > 127 and max(c[:3]) <= 70
    claro = lambda c: c[3] > 127 and min(c[:3]) >= 140 and max(c[:3]) >= 200 and (c[2] <= c[1] + 14 or d.startswith('north'))   # (blanco, o teñido de crema o de verde; azul es la camisa)
    oscuro = lambda c: c[3] > 127 and max(c[:3]) <= 110
    cerca = [(a, b) for a in (-1, 0, 1) for b in (-1, 0, 1) if a or b]

    def es_ojo(x, y):   # uno, dos o tres píxeles claros rodeados de piel y de negro (ni la camisa, ni los rulos, ni las canas)
        grupo, cola = {(x, y)}, [(x, y)]
        while cola:
            u, v = cola.pop()
            for a, b in cerca:
                q = (u + a, v + b)
                if q not in grupo and claro(ve(*q)):
                    grupo.add(q)
                    cola.append(q)
            if len(grupo) > 5:
                return False
        borde = {(u + a, v + b) for u, v in grupo for a, b in cerca} - grupo
        raros = sum(1 for q in borde if not piel(ve(*q)) and not oscuro(ve(*q)))
        mucha = sum(1 for a in range(-2, 3) for b in range(-2, 3) if piel(ve(x + a, y + b)))
        pupila = any(negro(ve(u + a, v + b)) for u, v in grupo for a, b in cerca if not a or not b)
        puro = any(min(ve(*q)[:3]) >= 225 for q in grupo)
        if len(grupo) > 3 and not puro:
            return False
        return pupila and mucha >= (9 if d.startswith('north') and not puro else 3) and raros <= (3 if puro else 1)

    if tumbado:
        cabeza = (lambda x, y: x >= x1 - 19) if oeste else (lambda x, y: x < x0 + 19)
    else:
        cabeza = lambda x, y: y <= y0 + 17
    vivos = [(x, y) for y in range(y0, y1) for x in range(x0, x1) if cabeza(x, y) and claro(p[x, y]) and es_ojo(x, y)]
    blancos = [q for q in vivos if min(p[q][:3]) >= 225]   # si se ven sus ojos blancos, lo crema de la frente o la chapa no lo son
    if len(blancos) >= (1 if d in ('east', 'west') else 2):
        vivos = blancos
    if d == 'south' and len({x // 4 for x, y in vivos}) < 2:   # (de frente, o los dos o ninguno)
        return f
    hondos = set()
    for x, y in vivos:
        lados = [(-1, 0), (1, 0)] if oeste else [(1, 0), (-1, 0)]
        if d in ('east', 'west') and not tumbado and negro(ve(x + lados[0][0], y)):   # (de perfil mira siempre hacia delante)
            hondos.add((x + lados[0][0], y))
            continue
        for a, b in lados + [(0, 1), (0, -1)]:
            if negro(ve(x + a, y + b)) and piel(ve(x + 2 * a, y + 2 * b)):
                hondos.add((x + a, y + b))
                break
    for q in hondos:
        p[q] = IRIS
    for q in vivos:
        p[q] = VIVO
    return f
