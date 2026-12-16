def lum(h):
    h=h.lstrip('#'); r,g,b=[int(h[i:i+2],16)/255 for i in (0,2,4)]
    f=lambda c: c/12.92 if c<=0.03928 else ((c+0.055)/1.055)**2.4
    return 0.2126*f(r)+0.7152*f(g)+0.0722*f(b)
def cr(a,b):
    la,lb=lum(a),lum(b); hi,lo=max(la,lb),min(la,lb); return (hi+0.05)/(lo+0.05)
P={
 'A light':dict(bg='F4F1EA',surface='FBF9F4',pressed='EAE5DA',ink='161513',muted='5C574F',accent='E8541E',onAccent='161513',accentText='A83A0F',accentLine='C94314',control='7E776C',danger='9E1B32',done='161513'),
 'A dark':dict(bg='151412',surface='1E1C19',pressed='2A2723',ink='F4F1EA',muted='B3ADA2',accent='E8541E',onAccent='161513',accentText='FF7A45',accentLine='E8541E',control='7D766B',danger='FF8FA0',done='F4F1EA'),
 'B light':dict(bg='F1E9DC',surface='FAF5EB',pressed='E6DCCB',ink='1E1712',muted='5E5245',accent='E9A21B',onAccent='1E1712',accentText='7A4E00',accentLine='A66A00',control='837564',danger='9A2330',done='1E1712'),
 'B dark':dict(bg='17120E',surface='211A15',pressed='2D241D',ink='F3EBDD',muted='BDB1A0',accent='F2B134',onAccent='17120E',accentText='F2B134',accentLine='F2B134',control='8C7F6E',danger='FF8E8E',done='F3EBDD'),
}
need=[('ink','bg',4.5),('ink','surface',4.5),('muted','bg',4.5),('muted','surface',4.5),('muted','pressed',4.5),('accentText','bg',4.5),('accentText','surface',4.5),('accentLine','bg',3.0),('control','bg',3.0),('control','surface',3.0),('onAccent','accent',4.5),('danger','bg',4.5),('danger','surface',4.5)]
for name,p in P.items():
    print(name)
    for a,b,t in need:
        v=cr(p[a],p[b]); print(f"  {a:10s} on {b:8s} {v:5.2f}  {'ok' if v>=t else 'FAIL (need %.1f)'%t}")
