"""Regenerate the small original boot mark with packaged OFL fonts."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

folder = Path(__file__).resolve().parent
n = 3
img = Image.new("RGBA", (520*n, 300*n), (0,0,0,0))
d = ImageDraw.Draw(img)
def coords(values): return tuple(round(x*n) for x in values)
def pts(values): return [coords(v) for v in values]
def rect(box, radius, fill, outline=None, width=1):
    d.rounded_rectangle(coords(box), radius* n, fill, outline, width*n)
def line(points, color, width=2):
    d.line(pts(points), color, width*n, joint="curve")
def ellipse(box, fill, outline=None, width=1):
    d.ellipse(coords(box),fill,outline,width*n)

# Closed, hand-stitched notebook with a tab and leaf ribbon.
rect((174,14,357,164),16,"#D8BAB8")
rect((171,8,354,157),15,"#FFE4DF","#845368",2)
rect((182,9,354,155),13,"#F5C6CF","#943951",2)
rect((202,21,342,141),9,"#FFF6E8","#845368",1)
rect((171,8,187,157),7,"#943951","#742B45",1)
d.polygon(pts([(307,141),(318,141),(318,173),(312,168),(307,173)]),fill="#547D64")
# Sewing stitches border.
for x in range(210,336,7):
    line([(x,26),(x+3,26)],"#CE93A0",1)
    line([(x,136),(x+3,136)],"#CE93A0",1)
for y in range(31,132,7):
    line([(207,y),(207,y+3)],"#CE93A0",1)
    line([(337,y),(337,y+3)],"#CE93A0",1)
# Pincushion berry: two lobes and a point. Sample Bezier boundaries.
def bezier(p0,p1,p2,p3,steps=20):
    return [tuple((1-t)**3*a+3*(1-t)**2*t*b+3*(1-t)*t*t*c+t**3*e for a,b,c,e in zip(p0,p1,p2,p3)) for t in [i/steps for i in range(steps+1)]]
berry = (bezier((269,72),(248,51),(228,65),(234,84)) +
         bezier((234,84),(236,107),(257,120),(269,127)) +
         bezier((269,127),(283,119),(300,98),(302,82)) +
         bezier((302,82),(307,59),(283,55),(269,72)))
d.polygon(pts(berry),fill="#C54C6A")
line(berry+[(269,72)],"#8B3B55",2)
leaves=[(243,66),(257,62),(250,52),(264,55),(269,45),(274,58),(288,51),(283,63),(298,65),(281,74),(269,68),(257,74)]
d.polygon(pts(leaves),fill="#547D64")
for x,y in [(245,80),(259,83),(281,81),(293,76),(251,98),(273,95),(286,96),(267,113),(279,107)]:
    line([(x,y),(x+2,y+4)],"#FFDFBC",2)
line([(287,65),(298,35)],"#735864",2)
ellipse((293,29,303,39),"#E7BF72","#917552")
# Reuse the handmade mark in the in-game notebook heading.
img.crop(coords((165,3,363,176))).resize((66,58),Image.Resampling.LANCZOS).save(folder/"notebook-mark.png",optimize=True)
# One quiet wordmark, in the existing title face.
font=ImageFont.truetype(str(folder/"type/Fraunces_700Bold.ttf"),38*n)
small=ImageFont.truetype(str(folder/"type/Nunito_700Bold.ttf"),14*n)
d.text(coords((260,180)),"Melody's",font=font,fill="#47283C",anchor="mt")
d.text(coords((260,222)),"Little World",font=font,fill="#47283C",anchor="mt")
d.text(coords((260,274)),"a room of your own",font=small,fill="#705161",anchor="mt")
img.resize((520,300),Image.Resampling.LANCZOS).save(folder/"boot-splash.png",optimize=True)
