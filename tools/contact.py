# Puts pictures side by side in one:  python tools/contact.py "build/looks/x/*.png" out.png <columns> <width of each>
import sys,glob
from PIL import Image
pat,out,cols,w=sys.argv[1],sys.argv[2],int(sys.argv[3]),int(sys.argv[4])
fs=sorted(sum([glob.glob(p) for p in pat.split(",")],[])); ims=[Image.open(f).convert("RGB") for f in fs]
ims=[i.resize((w,i.height*w//i.width)) for i in ims]; h=ims[0].height; rows=(len(ims)+cols-1)//cols
o=Image.new("RGB",(w*cols+4*(cols-1),h*rows+4*(rows-1)))
for k,i in enumerate(ims): o.paste(i,((k%cols)*(w+4),(k//cols)*(h+4)))
o.save(out); print(o.size,len(fs))
