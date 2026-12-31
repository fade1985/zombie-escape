# Recursos Humanos de Torre Velaria (31 dic, de las fotos del dueño, GPT), después de reducir sus muebles (py tools/muebles_gpt.py rhpuesto
# rhdirectivo rhlibreria rharchivadores rhreuniones rhpantalla rhcocina):
#   - lo que luce a oscuras (mueble-<tipo>-luz.png, que mueble.gd pinta encima): las pantallas, el flexo y el piloto del microondas
#   - la pantalla de gráficos, colgada: píxeles transparentes debajo
#   - la cristalera (cristalera.gd): con la madera acortada, para que quepa en la pared, y sus tres cristales, que en la imagen son verdes,
#     vacíos: el cristal, las grietas y la secretaria los pinta el juego
#   py tools/rrhh.py   (y luego Godot --headless --path . --import)
import json
from PIL import Image, ImageFilter

DIR = "assets/sprites/mueble-%s.png"
COLGADA = 8


def azul(x, y, r, g, b):
    return b > 170 and b > r * 1.7


def cocina(x, y, r, g, b):
    return (azul(x, y, r, g, b) and x > 50 and y > 15) or (x < 20 and g > 120 and g > r * 1.8)


def flexo(x, y, r, g, b):
    return x < 28 and y < 18 and r > 190 and g > 120 and b < 130


def grafico(x, y, r, g, b):   # (toda la pantalla, sin el marco)
    return 2 < x < 69 and 2 < y < 36


# la pantalla de gráficos, colgada (una sola vez: recién reducida mide 39 de alto)
ruta = DIR % "rhpantalla"
im = Image.open(ruta).convert("RGBA")
if im.height == 39:
    alta = Image.new("RGBA", (im.width, im.height + COLGADA), (0, 0, 0, 0))
    alta.paste(im, (0, 0))
    alta.save(ruta)
    with open(ruta.replace(".png", ".json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump({"cell": [alta.width, alta.height], "pivot": [alta.width // 2, alta.height], "scale": 1,
                   "anims": {"idle": {"fps": 1, "dirs": {"south": {"row": 0, "frames": 1}}}}}, f, indent=2)
        f.write("\n")

for nombre, luce, fuerza in [("rhpuesto", azul, 0.85), ("rhreuniones", azul, 0.85), ("rhcocina", cocina, 1.0), ("rhdirectivo", flexo, 1.0),
                             ("rhpantalla", grafico, 0.8)]:
    im = Image.open(DIR % nombre).convert("RGBA")
    nucleo = Image.new("RGBA", im.size, (0, 0, 0, 0))
    puntos = []
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = im.getpixel((x, y))
            if a and luce(x, y, r, g, b):
                nucleo.putpixel((x, y), (r, g, b, int(255 * fuerza)))
                puntos.append((x, y))
    halo = nucleo.convert("RGBa").filter(ImageFilter.GaussianBlur(1.2)).convert("RGBA")
    halo.putalpha(halo.split()[3].point(lambda v: min(90, int(v * 0.7))))
    Image.alpha_composite(halo, nucleo).save((DIR % nombre).replace(".png", "-luz.png"))
    print(nombre, len(puntos), "píxeles que lucen")

# la mesa de directivo: el borde de abajo del panel sale a puntitos (el contorno, casi negro, se mezcla con el fondo): fuera los sueltos
im = Image.open(DIR % "rhdirectivo").convert("RGBA")
for y in range(im.height - 20, im.height):
    for x in range(20, 66):
        if im.getpixel((x, y))[3] and not (im.getpixel((x - 1, y))[3] and im.getpixel((x + 1, y))[3]) and not im.getpixel((x, y + 1 if y + 1 < im.height else y))[3]:
            im.putpixel((x, y), (0, 0, 0, 0))
im.save(DIR % "rhdirectivo")

# la cristalera
im = Image.open("assets/sources/rrhh-gpt/cristalera-gpt.webp").convert("RGBA")
W, H = im.size
corta = Image.new("RGBA", (W, H - 40))   # (de la madera, 40 filas lisas menos)
corta.paste(im.crop((0, 0, W, 372)), (0, 0))
corta.paste(im.crop((0, 412, W, H)), (0, 372))
im = corta
caja = im.convert("L").point(lambda v: 255 if v > 5 else 0).getbbox()
verde = Image.new("L", im.size, 0)
px = im.load()
for y in range(im.height):
    for x in range(W):
        r, g, b, a = px[x, y]
        if g > 110 and g > r * 1.5 and g > b * 1.5:   # (y el verde que se mezcla con los bordes)
            verde.putpixel((x, y), 255)
            px[x, y] = (0, 0, 0, 0)
        elif max(r, g, b) < 6 and (y < caja[1] + 5 or y > caja[3] - 30 or x < caja[0] + 20 or x > caja[2] - 20):
            px[x, y] = (0, 0, 0, 0)
sale = im.crop(caja).convert("RGBa").resize((120, 47), Image.LANCZOS).convert("RGBA")
sale.putalpha(sale.split()[3].point(lambda v: 255 if v > 110 else 0))
for y in range(sale.height):   # (el verde que quede en los bordes, a gris)
    for x in range(sale.width):
        r, g, b, a = sale.getpixel((x, y))
        if a and g > max(r, b) + 6:
            sale.putpixel((x, y), (r, max(r, b), b, a))
huecos = verde.crop(caja).resize((120, 47), Image.LANCZOS).point(lambda v: 255 if v > 128 else 0)
sale.save("assets/sprites/cristalera-rrhh.png")
print("cristalera", sale.size, "· los cristales, en", huecos.getbbox())
