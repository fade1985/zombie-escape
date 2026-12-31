"""Las 8 vistas de la vecina a 48 px, quieta: ver tools/durmiente_vecina_48.py."""
import os
from PIL import Image
D='assets/sources/durmiente-vecina-48/'; os.makedirs(D+'giros/final',exist_ok=True)
h=lambda s:tuple(int(s[k:k+2],16) for k in (0,2,4))+(255,)
C={'P':h('ee9fd0'),'p':h('c976ab'),'d':h('8a4a74'),'g':h('4b4645'),'G':h('807a78')}
RULO=['PPPPp','pdppd','ddddd']           # un rulo tumbado
def pon(i,x0,y0,m):
    for y,s in enumerate(m):
        for x,c in enumerate(s):
            X,Y=x0+x,y0+y; p=i.getpixel((X,Y))
            if p[3]>127 and sum(p[:3])>110: i.putpixel((X,Y),C[c])   # (nunca encima del contorno)
def sombra(i,x0,y0,n):
    for x in range(x0,x0+n):
        p=i.getpixel((x,y0))
        if p[3]>127 and p[0]>90 and abs(p[0]-p[1])<25: i.putpixel((x,y0),C['G'])
SITIOS={'north':[(25,7),(25,12)],'north-east':[(23,6),(22,11)],'north-west':[(28,6),(29,11)]}
for d in 'south south-east east north-east north north-west west south-west'.split():
    i=Image.open(D+f'giros/b/{d}.png').convert('RGBA')
    for x,y in SITIOS.get(d,[]):
        pon(i,x,y,RULO); sombra(i,x,y+3,5)
    # la sangre solo está en su lado izquierdo del pecho: lo demás de ese rojo son flores
    lim={'east':(0,56),'north-east':(0,56),'north':(0,56),'north-west':(0,56),'west':(29,56)}.get(d)
    if lim:
        for y in range(18,47):
            for x in range(*lim):
                p=i.getpixel((x,y))
                if p==h('8a1218'): i.putpixel((x,y),h('904137'))
                elif p in (h('6b0c12'),h('5e1c1a')): i.putpixel((x,y),h('762f20'))
    i.save(D+f'giros/final/{d}.png')
