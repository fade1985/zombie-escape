# Las skins de Johnny para la web, en un zip aparte (20 dic; scripts/nucleo/skins_web.gd lo baja de fondo cuando hace falta;
# docs/WEB.md). El preset «Web» no las mete en el juego (su exclude_filter, un patrón por skin) y esto las junta: de cada hoja, su
# .tres y el dibujo ya importado. Se pasa después de exportar (con el proyecto importado). Lo hace solo el robot de GitHub:
#   py tools/skins_web.py                 deja web/skins.zip
#   py tools/skins_web.py otra/carpeta    lo deja ahí
#   py tools/skins_web.py --comprobar     solo mira que el preset deje fuera las de todas las skins (antes_de_version.py)
import glob
import os
import re
import sys
import zipfile

os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
leer = lambda ruta: open(ruta, encoding="utf-8").read()

skins = re.findall(r'^\t"(\w+)": \{"nombre"', leer("scripts/datos/skins.gd"), re.M)
web = leer("export_presets.cfg").split("[preset.0.options]")[0]
fuera = re.findall(r"assets/sprites/conserje-48-\*-(\w+)\.\*", web)
if not skins or set(skins) != set(fuera):
    sys.exit("El preset «Web» (export_presets.cfg, exclude_filter) no deja fuera las mismas skins que hay en skins.gd: faltan %s, sobran %s"
             % (sorted(set(skins) - set(fuera)), sorted(set(fuera) - set(skins))))
if "--comprobar" in sys.argv:
    print("Las %d skins van aparte en la web: bien" % len(skins))
    sys.exit()

destino = os.path.join(sys.argv[1] if len(sys.argv) > 1 else "web", "skins.zip")
hojas = 0
with zipfile.ZipFile(destino, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
    for skin in skins:
        for tres in sorted(glob.glob("assets/sprites/conserje-48-*-%s.tres" % skin)):
            dibujo = tres[:-5] + ".png"
            importado = re.search(r'^path="res://([^"]+)"', leer(dibujo + ".import"), re.M)[1]
            for ruta in (tres, dibujo + ".import", importado):
                z.write(ruta, ruta.replace("\\", "/"))
            hojas += 1
print("%s: %d hojas de %d skins, %.1f MB" % (destino, hojas, len(skins), os.path.getsize(destino) / 1e6))
