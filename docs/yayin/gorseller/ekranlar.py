# Play ekran görüntülerini çerçeveler: python docs/yayin/gorseller/ekranlar.py docs/yayin/gorseller
# Girdi: ham/*.png (emülatör, 1080x2400). Çıktı: ekran-*.png, 1080x1920 (9:16; Play uzun kenarı kısa kenarın en fazla 2 katı ister).
import sys
from PIL import Image, ImageDraw, ImageFont
out = sys.argv[1]
YESIL=(46,125,50); ZEMIN=(250,248,243); KOYU=(28,36,30); KENAR=(214,222,215)
b=ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',68)
ALTYAZI={
    '1-tara':'Barkodu kameraya göster',
    '2-kirmizi':'Alerjenin varsa anında uyarır',
    '3-yesil':'İçindekileri senin yerine okur',
    '4-profil':'Alerjenlerini bir kez seç',
    '5-oneri':'Yanlış yazsan da anlar',
    '6-koyu':'Koyu tema, 6 dil',
}
for ad,yazi in ALTYAZI.items():
    ham=Image.open(f'{out}/ham/{ad}.png').convert('RGB').crop((0,80,1080,2330))  # durum çubuğu ve alt çizgi gider
    h=1500; w=round(ham.width*h/ham.height); ekran=ham.resize((w,h),Image.LANCZOS)
    tuval=Image.new('RGB',(1080,1920),ZEMIN); d=ImageDraw.Draw(tuval)
    tw=d.textlength(yazi,font=b); d.text(((1080-tw)/2,130),yazi,font=b,fill=KOYU)
    d.rounded_rectangle([(1080-160)/2,250,(1080+160)/2,262],radius=6,fill=YESIL)
    x=(1080-w)//2; y=350
    d.rounded_rectangle([x-6,y-6,x+w+6,y+h+6],radius=52,fill=KENAR)
    maske=Image.new('L',(w,h),0); ImageDraw.Draw(maske).rounded_rectangle([0,0,w,h],radius=46,fill=255)
    tuval.paste(ekran,(x,y),maske)
    tuval.save(f'{out}/ekran-{ad}.png')
print('ok')
