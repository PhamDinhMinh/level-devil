"""frame access: fr.py RUN MS W H out.png  (reinterpret the frame buffer as W x H)"""
import sys, os, json, struct, mmap, zlib
Q=os.environ.get("QAPLAY_DIR") or os.path.expanduser("~/qaplay-runs")
def open_run(run):
    d=os.path.join(Q,run); m=json.load(open(os.path.join(d,"meta.json")))
    f=open(os.path.join(d,"frames.bin"),"rb"); data=mmap.mmap(f.fileno(),0,access=mmap.ACCESS_READ)
    n=m["cw"]*m["ch"]*4+8; N=len(data)//n
    ts=[struct.unpack(">q",data[i*n:i*n+8])[0] for i in range(N)]
    return m,data,n,[(t-m["t0"])/1e6 for t in ts]
def idx(ms_list,ms):
    import bisect
    i=bisect.bisect_left(ms_list,ms); return min(i,len(ms_list)-1)
def png(path,w,h,rgb):
    def ch(t,d): c=t+d; return struct.pack(">I",len(d))+c+struct.pack(">I",zlib.crc32(c)&0xffffffff)
    raw=b"".join(b"\0"+bytes(rgb[y*w*3:(y+1)*w*3]) for y in range(h))
    open(path,"wb").write(b"\x89PNG\r\n\x1a\n"+ch(b"IHDR",struct.pack(">IIBBBBB",w,h,8,2,0,0,0))+ch(b"IDAT",zlib.compress(raw))+ch(b"IEND",b""))
if __name__=="__main__":
    run,ms,W,H,out=sys.argv[1],float(sys.argv[2]),int(sys.argv[3]),int(sys.argv[4]),sys.argv[5]
    m,data,n,mss=open_run(run); i=idx(mss,ms); o=i*n+8
    src=data[o:o+W*H*4]; rgb=bytearray(W*H*3); rgb[0::3]=src[0::4]; rgb[1::3]=src[1::4]; rgb[2::3]=src[2::4]
    png(out,W,H,rgb); print(i,mss[i])
