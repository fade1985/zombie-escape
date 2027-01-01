# Convierte una hoja de sprites del juego de navegador (<id>.png + <id>.json) en un SpriteFrames de Godot (.tres).
# Uso (desde la raíz del proyecto):  py tools/hacer_frames.py assets/sprites/conserje-48
# Saca assets/sprites/conserje-48.tres con una animación por cada estado y dirección: "andar_se", "reposo_n"...
# Vale para cualquier hoja del juego (Johnny, Johnny con la fregona, zombis): pasa los estados que tenga.
# Se hace con un script porque son 8 direcciones × muchos fotogramas: a mano en el editor sería eterno.
import json
import sys

# Nombre de cada estado del juego en español (los que no estén aquí, o no estén en la hoja, no se pasan)
ESTADOS = {"walk": "andar", "idle": "reposo", "attack": "ataque", "hurt": "golpe", "death": "muerte",
           "attackwalk": "ataqueandando",   # golpear mientras anda, dibujado entero (tools/golpe_andando.py)
           "fx": "efectos",   # "efectos": fogonazo, humo y casquillo del disparo, para pintarlos encima al andar
           "fall": "caer",   # "caer": el superviviente se desploma y se queda tumbado (tools/superviviente.py), y el tropiezo de Johnny (tools/caida.py)
           "getup": "levantarse",   # y Johnny se levanta (tools/caida.py)
           "forzar": "forzar",   # "forzar": agachada con la ganzúa en la cerradura (solo al sur y al norte)
           "cojear": "cojear",   # "cojear": la farmacéutica herida en su rescate, arrastrando la pierna (tools/superviviente.py)
           "correr": "correr",   # "correr": la secretaria de Torre Velaria, huyendo (tools/superviviente.py)
           "still": "quieto", "throw": "lanzar", "roar": "grito",   # estos tres, de la portera
           # y los del científico de Velaria (6 dic; solo al sur y al norte, morir solo al sur): teclear en el panel de mandos,
           # gritar señalando, encogerse de miedo y, encogido, morir (tools/superviviente.py)
           "teclear": "teclear", "hablar": "hablar", "encogido": "encogido", "morir": "morir", "quemarse": "quemarse",
           # las de la rata topo del animalario (tools/rata_topo_limpiar.py): cavar hasta desaparecer, salir del suelo mordiendo y oler el aire
           "meterse": "meterse", "salir": "salir", "olisquear": "olisquear", "romperse": "romperse",   # (y la reina, cuando se le rompen las placas)
           "guardia": "guardia", "poner": "poner", "atrapado": "atrapado", "ciego": "ciego",   # las del cazador (tools/durmiente_cazador_48.py)
           "salto": "salto"}   # y el salto del durmiente grande de la Sala de especímenes (tools/hoja_112.py)
# Direcciones: sur, sureste, este, noreste, norte, noroeste, oeste, suroeste
DIRS = {"south": "s", "south-east": "se", "east": "e", "north-east": "ne",
        "north": "n", "north-west": "no", "west": "o", "south-west": "so"}

base = sys.argv[1]
meta = json.load(open(base + ".json", encoding="utf-8"))
cw, ch = meta["cell"]
ruta_png = "res://" + base.replace("\\", "/") + ".png"   # cómo la llama Godot

subs = []   # un recorte (AtlasTexture) por fotograma
anims = []
for estado, es in ESTADOS.items():
    if estado not in meta["anims"]:
        continue
    a = meta["anims"][estado]
    for d, dd in DIRS.items():
        if d not in a["dirs"]:
            continue   # hay animaciones dibujadas solo en alguna dirección (el grito de la portera, solo al sur)
        info = a["dirs"][d]
        frames = []
        duraciones = info.get("durations", [1.0] * info["frames"])   # cuánto dura cada dibujo (1 = lo normal)
        for f in range(info["frames"]):
            sid = f"t{len(subs)}"
            if "rects" in info:
                # hoja apretada (tools/hoja_112.py): cada fotograma recortado, con su sitio dentro de la casilla
                # ("margin"), para que en Godot siga midiendo la casilla entera y los pies sigan en su sitio
                x, y, w, h, mx, my = info["rects"][f]
                subs.append(f'[sub_resource type="AtlasTexture" id="{sid}"]\natlas = ExtResource("hoja")\n'
                            f'region = Rect2({x}, {y}, {w}, {h})\nmargin = Rect2({mx}, {my}, {cw - w}, {ch - h})\n')
            else:
                col = info.get("col", 0) + f
                subs.append(f'[sub_resource type="AtlasTexture" id="{sid}"]\natlas = ExtResource("hoja")\n'
                            f'region = Rect2({col * cw}, {info["row"] * ch}, {cw}, {ch})\n')
            frames.append(f'{{"duration": {float(duraciones[f])}, "texture": SubResource("{sid}")}}')
        anims.append(f'{{"frames": [{", ".join(frames)}], "loop": {str(a.get("loop", True)).lower()}, '
                     f'"name": &"{es}_{dd}", "speed": {float(a.get("fps", 8))}}}')

with open(base + ".tres", "w", encoding="utf-8", newline="\n") as out:
    out.write(f'[gd_resource type="SpriteFrames" load_steps={len(subs) + 2} format=3]\n\n')
    out.write(f'[ext_resource type="Texture2D" path="{ruta_png}" id="hoja"]\n\n')
    out.write("\n".join(subs))
    out.write("\n[resource]\nanimations = [" + ", ".join(anims) + "]\n")
print(f"{base}.tres: {len(anims)} animaciones, {len(subs)} fotogramas")
