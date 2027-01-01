"""Las guías del arrastrado a la escala del vecino (su cabeza medía 17x17 y la del vecino, 13x14): de frente (el elegido, con la cabeza a 15 de
alto y la chaqueta aclarada) y de perfil (cuerpo dibujado a mano, más largo, con la cabeza de perfil del vecino y el pelo más oscuro)
→ giros/guia-south, -east y -west, que se mandan a rotate_image (textos-pixellab.txt)."""
from PIL import Image
D='assets/sources/durmiente-arrastrado-48/'; VE='assets/sources/durmiente-vecino-48/'
def claro(c):   # la chaqueta: marrones -> tostado claro
    r,v,a,t=c
    if t<128 or max(r,v,a)<38 or not (r>v>a and r-a>14): return c
    if (r,v,a)==(126,121,109): return c
    l=max(r,v,a)
    return {0:(92,66,38,255),1:(128,94,56,255),2:(168,128,80,255),3:(196,154,100,255)}[0 if l<50 else 1 if l<82 else 2 if l<108 else 3]
def quita_filas(i,fs):
    o=Image.new('RGBA',i.size); y=i.height-1
    for k in range(i.height-1,-1,-1):
        if k in fs: continue
        o.paste(i.crop((0,k,i.width,k+1)),(0,y)); y-=1
    return o
T={'N':(5,5,5),'T':(168,128,80),'L':(196,154,100),'D':(128,94,56),'S':(92,66,38),'R':(140,22,24),'r':(80,14,16),'C':(196,78,58),'V':(126,168,98),'v':(76,104,71),'c':(154,188,122)}
P='''28|                    NNNNNN
29|              NNNNNNTLLLLNN
30|        NNNNNNTTLLLLLLTTTTDN
31|    NNNNTTLLLLLLLLTTTTTTTTDDN
32|  NNTTLLLLLLTTTTTTTNTTTTTTTDDN
33| NrTTLLLTTTTTTTTTTNTLLLTTTTDDN
34| NRrTTTTTTTTTTTTDNTLLLTTTNDDSN
35|NrRRDTTTTTTTTTTDDNTLLTTTDNSSTTN
36|NRRrDTTTDTTTTTDDDNTLTTTDN NTTTN
37|NRCRDDTTTDDDDDDDDNTTTTTDN  NTTDN
38|NRRrDDDDDDDDDDDDDNTTTTDN   NNDDNN
39|NrRRSDDDDDDDDDSSSNTTTTDN    NVVVN
40| NRrSSDDDDSSSSSSSNTTTDDN    NcVVvN
41| NNrSSSSSSSSNNNNNNTTDDDN     NNNNN
42|   NNNNNNNNN     NDDDDSN
43|                 NvVVVVN
44|                 NVcVVVVN
45|                  NVNVNVN
46|                   N N N'''
def pelo(i):   # el pelo, castaño más oscuro
    q=i.load()
    for y in range(i.height):
        for x in range(i.width):
            r,v,a,t=q[x,y]
            if t>127 and r>v>=a and r-a>12: q[x,y]=(int(r*.72),int(v*.74),int(a*.78),255)
            if (r,v,a) in((190,110,255),(122,40,205)): q[x,y]=(248,248,235,255) if r==190 else (10,10,10,255)
    return i
e=Image.new('RGBA',(64,64)); p=e.load()
for l in P.split('\n'):
    y,f=l.split('|')
    for k,c in enumerate(f):
        if c!=' ': p[12+k,int(y)]=T[c]+(255,)
h=Image.open(VE+'animaciones/rotaciones/east.png').convert('RGBA'); hp=h.load()
for y in range(48):
    for x in range(48):
        r,v,a,t=hp[x,y]
        if y>14 or (y>=11 and x<23) or (a>v and a>110 and r!=190 and r!=122): hp[x,y]=(0,0,0,0)
e.alpha_composite(pelo(h),(14,17))
for y in range(26,36):   # (restos de la camisa del vecino)
    for x in range(64):
        if p[x,y][3] and p[x,y][2]>p[x,y][1]+10: p[x,y]=T['S']+(255,)
e.save(D+'giros/guia-east.png'); e.transpose(Image.FLIP_LEFT_RIGHT).save(D+'giros/guia-west.png')
s=Image.open(D+'giros/south64.png').convert('RGBA'); p=s.load(); cab=Image.new('RGBA',(64,64)); q=cab.load()
for y in range(17,35):
    for x in range(64):
        piel=p[x,y][1]>p[x,y][0]
        if p[x,y][3]<128: continue
        if (23<=x<=38 and y<=26) or (25<=x<=37 and y in(27,28)) or (27<=x<=35 and y<=34 and (piel or max(p[x,y][:3])<50 or y<33)):
            q[x,y]=p[x,y]; p[x,y]=(0,0,0,0)
for y in range(64):
    for x in range(64): p[x,y]=claro(p[x,y])
cab=pelo(quita_filas(cab,(20,23,31))) # tres filas menos: 15 de alto, como el vecino
c2=Image.new('RGBA',(64,64)); c2.paste(cab,(0,-29)); b=cab.getbbox(); c2=Image.new('RGBA',(64,64)); c2.paste(cab.crop(b),(b[0],35-(b[3]-b[1])))
s.alpha_composite(c2); s.save(D+'giros/guia-south.png'); print('cabeza',b[2]-b[0],b[3]-b[1])
