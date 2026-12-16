"""sh.py RUN FROM TO STEP COLS [x,y,w,h capture crop] [zoom] -> sheet png path"""
import sys
import os
_H=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,_H); sys.path.insert(0,os.path.join(_H,"..","android"))
from fr import *
import qaplay
run=sys.argv[1]; a,b,st=float(sys.argv[2]),float(sys.argv[3]),float(sys.argv[4]); cols=int(sys.argv[5])
m,data,n,mss=open_run(run); cw,ch=m["cw"],m["ch"]
if len(sys.argv)>6: bx,by,bw,bh=map(int,sys.argv[6].split(","))
else: bx,by,bw,bh=(0,0,252,252) if cw==252 else (56,0,448,252)
zoom=int(sys.argv[7]) if len(sys.argv)>7 else 1
picks=[];want=a
for i,ms in enumerate(mss):
    if want<=ms<=b: picks.append((ms,i)); want=ms+st
picks=picks[:40]
rows=(len(picks)+cols-1)//cols; pad=2; tw,th=bw*zoom,bh*zoom
W,H=cols*(tw+pad)+pad,rows*(th+pad)+pad
buf=bytearray(b"\xff"*(W*H*3))
for k,(ms,i) in enumerate(picks):
    gx,gy=pad+(k%cols)*(tw+pad),pad+(k//cols)*(th+pad)
    o=i*n+8
    for y in range(bh):
        o0=o+((by+y)*cw+bx)*4; src=data[o0:o0+bw*4]
        rgb=bytearray(bw*3); rgb[0::3],rgb[1::3],rgb[2::3]=src[0::4],src[1::4],src[2::4]
        if zoom>1:
            z=bytearray(tw*3)
            for q in range(zoom):
                z[q*3::zoom*3],z[q*3+1::zoom*3],z[q*3+2::zoom*3]=rgb[0::3],rgb[1::3],rgb[2::3]
            rgb=z
        for q in range(zoom):
            oo=((gy+y*zoom+q)*W+gx)*3; buf[oo:oo+tw*3]=rgb
    qaplay.draw_text(buf,W,gx,gy,"%.1f"%(ms/1000),scale=1)
p="%s/s_%s_%d_%d.png"%(os.getcwd(),run,a,b); qaplay.write_png(p,W,H,buf); print(p,len(picks))
