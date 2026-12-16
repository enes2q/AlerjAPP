# Mağaza görsellerini ve eski Android (6-7.1) için PNG ikonları üretir:
#   python docs/yayin/gorseller/uret.py docs/yayin/gorseller mobil/android/app/src/main/res
# Çizim, mobil/android/app/src/main/res/drawable/ic_launcher_foreground.xml ile aynı
# (108 birimlik tuval). Birini değiştirirsen ötekini de değiştir.
import sys
from PIL import Image, ImageDraw, ImageFont

out = sys.argv[1]
res = sys.argv[2] if len(sys.argv) > 2 else None
YESIL = (46, 125, 50); ZEMIN = (250, 248, 243); KOYU = (28, 36, 30); ACIK = (232, 242, 233)
KENAR = (214, 226, 214)
S = 4  # dört kat büyük çiz, sonra küçült: kenarlar yumuşak olsun

def bez(p0, p1, p2, p3, n=60):
    return [tuple((1-t)**3*a + 3*(1-t)**2*t*b + 3*(1-t)*t**2*c + t**3*d for a, b, c, d in zip(p0, p1, p2, p3))
            for t in [i/n for i in range(n+1)]]

KALKAN = ([(54, 27), (76, 35), (76, 54)]
          + bez((76, 54), (76, 67.5), (66.5, 77.5), (54, 82))[1:]
          + bez((54, 82), (41.5, 77.5), (32, 67.5), (32, 54))[1:]
          + [(32, 35)])
CIZGILER = [(41, 44), (46, 48), (50, 52), (54, 58), (60, 62), (64, 67)]  # x aralıkları, y 42-64

def kalkan(d, ox, oy, k, delik):
    """Kalkanı (ox, oy) köşesinden k ölçeğiyle çizer; barkod çizgileri `delik` renginde."""
    d.polygon([(ox + x*k, oy + y*k) for x, y in KALKAN], fill=YESIL)
    for x0, x1 in CIZGILER:
        d.rectangle([ox + x0*k, oy + 42*k, ox + x1*k - 1, oy + 64*k - 1], fill=delik)

def ciz(w, h, cizim, mod='RGB', zemin=ZEMIN):
    im = Image.new(mod, (w*S, h*S), zemin)
    cizim(ImageDraw.Draw(im))
    return im.resize((w, h), Image.LANCZOS)

# 512x512 Play ikonu: tam kare (köşeleri Play yuvarlar); kalkan ortada, 90 birim = 512 px
def play(d):
    k = 512*S/90
    kalkan(d, 256*S - 54*k, 256*S - 54.5*k, k, ZEMIN)
ciz(512, 512, play).save(f'{out}/play-ikon-512.png')

# 1024x500 tanıtım görseli
def tanitim(d):
    d.rounded_rectangle([60*S, 70*S, 420*S, 430*S], radius=48*S, fill=ACIK)
    k = 360*S/108
    kalkan(d, 60*S, 70*S - 0.5*k, k, ACIK)
    b = ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf', 92*S)
    n = ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf', 38*S)
    d.text((470*S, 130*S), 'AlerjApp', font=b, fill=YESIL)
    for i, s in enumerate(['Barkodu okut,', 'alerjenlerini anında gör.']):
        d.text((474*S, (265 + i*52)*S), s, font=n, fill=KOYU)
ciz(1024, 500, tanitim).save(f'{out}/tanitim-1024x500.png')

# Android 6-7.1 uyarlanabilir ikon bilmez, mipmap PNG'yi gösterir: yuvarlak köşeli kirik beyaz kare
if res:
    for klasor, px in [('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)]:
        def eski(d, px=px):
            m = px*S/48            # 1dp kenar boşluğu
            kenar = px*S - 2*m
            d.rounded_rectangle([m, m, px*S - m, px*S - m], radius=kenar*0.2, fill=ZEMIN, outline=KENAR, width=max(1, int(m/2)))
            k = kenar/72           # kare, uyarlanabilir ikonun görünen 72 birimi
            kalkan(d, m - 18*k, m - 18*k, k, ZEMIN)
        ciz(px, px, eski, 'RGBA', (0, 0, 0, 0)).save(f'{res}/mipmap-{klasor}/ic_launcher.png')
print('ok')
