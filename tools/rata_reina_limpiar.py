# Los fotogramas de PixelLab de la reina de las ratas topo, limpios y todos en el mismo sitio (20 dic, como rata_topo_limpiar.py): de
# pixellab/crudo/<placas|heridas> salen los de <placas|heridas>/animaciones/<animación>/<dirección>, en un lienzo de 240 × 240
# con la pose (176 × 176) en el centro. Fuera las manchas y estrellas rojas de cómic y lo que queda suelto (menos al romperse las placas,
# que son ellas las que vuelan). Al meterse y al salir, lo que falta para que se hunda del todo: el dibujo baja y el suelo lo corta.
# Esas carpetas no van en git (son copias de crudo y pesan): si faltan, se rehacen con esto. Y de ellas, las dos hojas del juego:
# Uso: py tools/rata_reina_limpiar.py   y luego   py tools/hoja_112.py rata-reina-gpt/placas   (y rata-reina-gpt/heridas)
import glob
import os
import shutil
from PIL import Image, ImageDraw
import numpy as np

B = "assets/sources/rata-reina-gpt/"
C = B + "pixellab/"
LADO, M = 240, 32
JUNTAS = {"andar": ("andar_entero", "andar_entero_2", "andar_north"), "meterse": ("meterse", "meterse_north"),
          "salir": ("salir_mordiendo", "salir_mordiendo_2", "salir_north"), "olisquear": ("olisquear", "olisquear_north"),
          "golpe": ("golpe", "golpe_atras", "golpe_north"), "muerte": ("muerte", "muerte_north"),
          "romperse": tuple("romperse_" + d for d in ("south", "south-east", "east", "north-east", "north"))}
FUERA = {("heridas", "golpe", "south-east"): (1,)}      # (la mancha roja le tapa la pata)
SUELO = 8                                               # de la garra más baja hacia arriba, dónde está el suelo al hundirse
BAJAR, SUBIR = (16, 36, 58, 82), (70, 34, 12)           # lo que baja en cada fotograma de más


def pose(version, d):
    de = {"placas": "poses", "heridas": "poses-sin-placas"}[version]
    nombre = "north-nuca" if (version, d) == ("placas", "north") else d
    return Image.open(C + de + "/" + nombre + ".png").convert("RGBA")


def limpio(m, suelto):
    a = np.array(m)
    a[a[..., 3] < 128] = 0
    r, g, b = (a[..., i].astype(int) for i in range(3))
    a[(r > 150) & (g < 45) & (b < 45) & (r - np.maximum(g, b) > 130)] = 0
    if not suelto:
        t = Image.fromarray(np.where(a[..., 3] > 0, 255, 0).astype(np.uint8)).copy()
        mejor, cual = 0, 0
        for n in range(1, 60):                          # (se queda el trozo más grande)
            ys, xs = np.where(np.array(t) == 255)
            if not len(ys):
                break
            ImageDraw.floodfill(t, (int(xs[0]), int(ys[0])), n)
            cuantos = int((np.array(t) == n).sum())
            if cuantos > mejor:
                mejor, cual = cuantos, n
        a[np.array(t) != cual] = 0
    return Image.fromarray(a)


def hundida(m, baja, suelo):
    k = Image.new("RGBA", m.size)
    k.alpha_composite(m.crop((0, 0, LADO, suelo - baja)), (0, baja))
    return k


if __name__ == "__main__":
    for version in ("placas", "heridas"):
        shutil.rmtree(B + version + "/animaciones", ignore_errors=True)
        os.makedirs(B + version + "/animaciones/rotaciones")
        for d in ("south", "south-east", "east", "north-east", "north"):
            pose(version, d).save(B + version + "/animaciones/rotaciones/" + d + ".png")
        for anim, carpetas in JUNTAS.items():
            for de in (d for c in carpetas for d in sorted(glob.glob(C + "crudo/%s/%s/*" % (version, c)))):
                d = os.path.basename(de)
                p = pose(version, d)
                fotos = [Image.open(f).convert("RGBA") for f in sorted(glob.glob(de + "/*.png"))]
                caja = p.getbbox()
                if anim == "andar":                     # (no guarda la pose: está en medio del lienzo)
                    x, y = (LADO - fotos[0].width) // 2, (LADO - fotos[0].height) // 2
                else:                                   # (el primero es la pose)
                    c0 = limpio(fotos[0], False).getbbox()
                    x, y = M + caja[0] - c0[0], M + caja[1] - c0[1]
                salen = []
                for i, f in enumerate(fotos):
                    if i in FUERA.get((version, anim, d), ()):
                        continue
                    k = Image.new("RGBA", (LADO, LADO))
                    k.paste(f, (x, y))
                    salen.append(limpio(k, anim == "romperse"))
                suelo = M + caja[3] - SUELO
                if anim == "meterse":
                    salen += [hundida(salen[-1], b, suelo) for b in BAJAR]
                elif anim == "salir":
                    salen = [hundida(salen[2], b, suelo) for b in SUBIR] + salen[3:]
                sitio = B + "%s/animaciones/%s/%s/" % (version, anim, d)
                os.makedirs(sitio)
                for i, f in enumerate(salen):
                    f.save(sitio + "frame_%03d.png" % i)
                print(version, anim, d, len(salen), (x, y))
