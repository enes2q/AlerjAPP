# Mağaza görsellerini üretir: python docs/yayin/gorseller/uret.py docs/yayin/gorseller
import sys
from PIL import Image, ImageDraw, ImageFont
out = sys.argv[1]
YESIL=(46,125,50); ZEMIN=(250,248,243); KOYU=(28,36,30); ACIK=(232,242,233)
def bez(p0,p1,p2,p3,n=40):
    return [tuple((1-t)**3*a+3*(1-t)**2*t*b+3*(1-t)*t**2*c+t**3*d for a,b,c,d in zip(p0,p1,p2,p3)) for t in [i/n for i in range(n+1)]]
def kalkan(d, ox, oy, k):
    # ic_launcher_foreground.xml ile ayni yol (108 birimlik tuval)
    pts=[(54,27),(76,35),(76,54)]+bez((76,54),(76,67.5),(66.5,77.5),(54,82))[1:]+bez((54,82),(41.5,77.5),(32,67.5),(32,54))[1:]+[(32,35)]
    d.polygon([(ox+x*k, oy+y*k) for x,y in pts], fill=YESIL)
    tik=[(43,54.5),(51,62.5),(65.5,46.5)]
    d.line([(ox+x*k, oy+y*k) for x,y in tik], fill=ZEMIN, width=int(5.5*k), joint='curve')
    for x,y in (tik[0],tik[-1]):
        r=5.5*k/2; d.ellipse([ox+x*k-r, oy+y*k-r, ox+x*k+r, oy+y*k+r], fill=ZEMIN)
def ss(w,h,cizim):
    S=4; im=Image.new('RGB',(w*S,h*S),ZEMIN); cizim(ImageDraw.Draw(im),S); return im.resize((w,h),Image.LANCZOS)
# 512x512 Play ikonu: kalkan 108'lik tuvalin ortasi, ~%62 yukseklik
k=512*4/90
ss(512,512,lambda d,S: kalkan(d, (512*S-108*k)/2, (512*S-108*k)/2+1.5*k, k)).save(f'{out}/play-ikon-512.png')
# 1024x500 tanitim gorseli
def tanitim(d,S):
    d.rectangle([0,0,1024*S,500*S],fill=ZEMIN)
    d.rounded_rectangle([60*S,70*S,420*S,430*S],radius=48*S,fill=ACIK)
    kk=360*S/108; kalkan(d,60*S,70*S+4*S,kk)
    b=ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',92*S)
    n=ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',38*S)
    d.text((470*S,130*S),'AlerjApp',font=b,fill=YESIL)
    for i,s in enumerate(['Barkodu okut,','alerjenlerini anında gör.']):
        d.text((474*S,(265+i*52)*S),s,font=n,fill=KOYU)
ss(1024,500,tanitim).save(f'{out}/tanitim-1024x500.png')
print('ok')
