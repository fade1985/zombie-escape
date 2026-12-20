"""Prepara las animaciones de la rata topo obrera (20 dic) para montar su hoja: coge las de PixelLab tal cual
(assets/sources/rata-topo-gpt/pixellab/) y deja las limpias en animaciones/, donde las busca tools/hoja_112.py.

  - Fuera las motas, las rayas y los fogonazos sueltos que PixelLab pinta solo.
  - De espaldas en diagonal (north-east) le pintaba el hocico rosa chillón y los ojos negros: del color de las demás, y blancos.
  - «meterse»: al final le quedaba el culo fuera; se añaden HUNDE dibujos en los que sigue bajando hasta desaparecer.
  - «salir»: PixelLab la dibuja ya fuera; delante se ponen los dibujos en los que asoma del suelo, con la boca abierta.
El suelo es una línea recta (lo de abajo del dibujo): lo que baja de ella no se ve. El montón de tierra lo tapa en el juego.

Uso (desde la carpeta del proyecto):  py tools/rata_topo_limpiar.py  y luego  py tools/hoja_112.py rata-topo-gpt
"""
import colorsys, glob, os, shutil
import numpy as np
from PIL import Image

B = 'assets/sources/rata-topo-gpt/'
DIRS = ['south', 'south-east', 'east', 'north-east', 'north']
HUNDE = [(0.28, 5), (0.58, 9), (0.85, 12), (1.0, 14)]          # cuánto ha bajado (de su alto) y cuánto ha avanzado
ASOMA = [(0.72, 0), (0.38, 0), (0.12, 0)]
AVANZA = {'south': (0, 0), 'south-east': (1, 0), 'east': (1, 0), 'north-east': (1, 0), 'north': (0, 0)}
# salir: el dibujo con el que asoma y los que van después
SALIR = {'south': (4, [3, 4, 5, 6, 7, 8]), 'south-east': (3, [2, 3, 4, 5, 6, 8]), 'east': (3, [3, 4, 5, 6, 7, 8]),
         'north-east': (3, [3, 4, 4, 5, 6, 8]), 'north': (5, [5, 6, 6, 7, 8, 8])}


def grupos(m):
    """Los trozos de píxeles que se tocan."""
    quedan, res = set(zip(*np.where(m))), []
    while quedan:
        g, pila = [], [quedan.pop()]
        while pila:
            y, x = pila.pop()
            g.append((y, x))
            for n in ((y + a, x + b) for a in (-1, 0, 1) for b in (-1, 0, 1)):
                if n in quedan:
                    quedan.discard(n)
                    pila.append(n)
        res.append(g)
    return sorted(res, key=len, reverse=True)


def limpiar(f, anim, d):
    a = np.array(f).astype(int)
    a[a[..., 3] < 128] = 0
    for g in grupos(a[..., 3] > 0)[1:]:          # solo la rata: lo suelto, fuera
        for q in g:
            a[q] = 0
    ancho = a.shape[1]
    if d == 'north-east' and anim != 'correr':
        r, g_, b = a[..., 0], a[..., 1], a[..., 2]
        xx = np.arange(ancho)[None, :].repeat(a.shape[0], 0)
        cabeza = (a[..., 3] > 0) & (xx > ancho * 0.6)
        for y, x in zip(*np.where(cabeza & (r > g_ * 1.5) & (r > 90) & (b > g_))):      # el hocico, rosa chillón
            v = r[y, x] / 255
            a[y, x, :3] = [round(c * 255) for c in colorsys.hsv_to_rgb(12 / 360, 0.46, v * 0.92)]
        # los ojos: el negro pegado a un brillo blanco, rodeado de piel
        brillo = cabeza & (a[..., :3].min(2) > 200)
        for y, x in zip(*np.where(brillo)):
            trozo = a[y - 4:y + 5, x - 4:x + 5]
            if (trozo[..., 3] > 0).all():
                trozo[trozo[..., :3].max(2) < 60] = (222, 226, 206, 255)
    return Image.fromarray(a.astype(np.uint8), 'RGBA')


def bajar(f, cuanto, dx, suelo):
    """El dibujo, "cuanto" píxeles más abajo y "dx" más adelante, sin lo que queda por debajo del suelo."""
    out = Image.new('RGBA', f.size, (0, 0, 0, 0))
    out.paste(f, (dx, cuanto))
    out.paste((0, 0, 0, 0), (0, suelo, f.width, f.height))
    return out


for ruta in glob.glob(B + 'animaciones/*'):
    if not ruta.endswith('rotaciones'):
        shutil.rmtree(ruta)
for anim in ('correr', 'golpe', 'meterse', 'muerte', 'olisquear', 'salir'):
    for d in DIRS:
        fs = [limpiar(Image.open(p).convert('RGBA'), anim, d) for p in sorted(glob.glob(f'{B}pixellab/{anim}/{d}/frame_*.png'))]
        if anim == 'meterse':
            ult = fs[-1]
            x0, y0, x1, y1 = ult.getbbox()
            for k, dx in HUNDE[:-1]:
                fs.append(bajar(ult, round((y1 - y0) * k), dx * AVANZA[d][0], y1))
            fs.append(Image.new('RGBA', ult.size, (0, 0, 0, 0)))
            fs[-1].putpixel((ult.width // 2, y1 - 1), (5, 2, 2, 255))      # (vacío: ya está debajo)
        if anim == 'salir':
            con, siguen = SALIR[d]
            suelo = fs[0].getbbox()[3]
            x0, y0, x1, y1 = fs[con].getbbox()
            fs = [bajar(fs[con], round((suelo - y0) * k), 0, suelo) for k, _ in ASOMA] + [fs[n] for n in siguen]
        os.makedirs(f'{B}animaciones/{anim}/{d}')
        for n, f in enumerate(fs):
            f.save(f'{B}animaciones/{anim}/{d}/frame_{n:03d}.png')
    print(anim, 'lista')
