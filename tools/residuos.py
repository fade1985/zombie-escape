# Lo que luce a oscuras en los muebles de la zona de residuos de la torre (31 dic, el dueño), después de reducirlos (py tools/muebles_gpt.py
# rescontenedor_roto ...): el mutágeno del tanque, del contenedor roto y de los bidones, y el piloto y los botones de la compactadora.
# mueble-<tipo>-luz.png, que mueble.gd pinta encima y sin oscuridad.
#   py tools/residuos.py   (y luego Godot --headless --path . --import)
from PIL import Image, ImageFilter

DIR = "assets/sprites/mueble-%s.png"


def morado(x, y, r, g, b):
    return b > 90 and b > g * 1.6 and r > g * 1.25


def piloto(x, y, r, g, b):   # (la caja de mandos, arriba a la izquierda: el resto es naranja y no luce)
    return 9 <= x <= 18 and 23 <= y <= 42 and ((r > 170 and g < 60 and b > 25) or (g > 100 and g > r * 1.5))


for nombre, luce, fuerza in [("restanque", morado, 1.0), ("rescontenedor_roto", morado, 0.75), ("resbidones", morado, 0.75), ("rescompactadora", piloto, 1.0)]:
    im = Image.open(DIR % nombre).convert("RGBA")
    nucleo = Image.new("RGBA", im.size, (0, 0, 0, 0))
    n = 0
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = im.getpixel((x, y))
            if a and luce(x, y, r, g, b):
                nucleo.putpixel((x, y), (r, g, b, int(255 * fuerza)))
                n += 1
    halo = nucleo.convert("RGBa").filter(ImageFilter.GaussianBlur(1.2)).convert("RGBA")
    halo.putalpha(halo.split()[3].point(lambda v: min(90, int(v * 0.7))))
    Image.alpha_composite(halo, nucleo).save((DIR % nombre).replace(".png", "-luz.png"))
    print(nombre, n, "píxeles que lucen")
