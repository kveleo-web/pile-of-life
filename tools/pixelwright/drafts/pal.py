# studio key letter -> (studio slot, v1 hex). Preview uses v2 via palette index.
from PIL import Image
KEYS = {'a':1,'A':2,'r':3,'p':4,'g':5,'0':6,'1':7,'2':8,'3':9,'4':10,'5':11,'6':12,'7':13,
        'i':14,'I':15,'q':16,'w':17,'e':18,'y':19,'z':20,'h':21,'j':22,'k':23,'l':24,
        'M':25,'N':26,'O':27,'P':28,'Q':29,'R':30,'S':31,'T':32}
STUDIO = {1:'1c1820',2:'e8c872',3:'c9584a',4:'d98fb0',5:'8fbf7a',6:'0d0a0e',7:'2a2430',8:'3d3546',9:'5a5066',10:'7f7489',11:'b4a3b8',12:'d6cbd8',13:'f2ecef',14:'0f5a4a',15:'2f8a6e',16:'18202e',17:'26354a',18:'3f5a78',19:'7a9cba',20:'c4dbe8',21:'6b4034',22:'b97e68',23:'e8946a',24:'f6d6c8',25:'3f7a7c',26:'5a7d8c',27:'7d7088',28:'9a7a52',29:'b8913a',30:'7a3a4c',31:'4e1820',32:'1e0a0c'}
R=__import__('os').path.join(__import__('os').path.dirname(__file__),'..','..','..','assets')+'/'
v1=[l.strip() for l in open(R+'palette_v1.hex') if l.strip() and not l.startswith(';')]
v2=[l.strip() for l in open(R+'palette.hex') if l.strip() and not l.startswith(';')]
def rgb(h): return tuple(int(h[i:i+2],16) for i in (0,2,4))
def v2col(k): return rgb(v2[v1.index(STUDIO[KEYS[k]])])
def sprite(rows):
    w=max(len(r) for r in rows); im=Image.new('RGBA',(w,len(rows)),(0,0,0,0))
    for y,r in enumerate(rows):
        for x,c in enumerate(r):
            if c!='.': im.putpixel((x,y),v2col(c)+(255,))
    return im
def sheet(sprites, S=8, bg=(11,12,18), gap=4, path='prev.png'):
    W=sum(s.width+gap for s in sprites)+gap; H=max(s.height for s in sprites)+2*gap
    out=Image.new('RGBA',(W*S,H*S),bg+(255,)); x=gap
    for s in sprites:
        out.alpha_composite(s.resize((s.width*S,s.height*S),Image.NEAREST),(x*S,gap*S)); x+=s.width+gap
    out.save(path)
def keys_for(rows):
    used=sorted(set(''.join(rows))-{'.'}); d={k:f'#{KEYS[k]}' for k in used}; d['.']='transparent'; return d

# the studio's keys are case-insensitive: uppercase design letters go out as symbols
TR = {'A':'$','I':'%','M':'&','P':'+','Q':'=','N':'?','O':'@','R':'!','S':'~','T':'^'}
def emit(rows, x0=0):
    out=[''.join(TR.get(c,c) for c in r) for r in rows]
    keys={TR.get(k,k):v for k,v in keys_for(rows).items()}
    g=['|'.join(r[i:i+8] for i in range(0,len(r),8)) for r in out]
    import json; return json.dumps(keys), '\n'.join(g)
def compose(parts, X, h):
    """parts: {name: rows}; X: {name: x}; returns rows covering min..max x."""
    x0=min(X[n] for n in parts); x1=max(X[n]+len(parts[n][0]) for n in parts)
    rows=[]
    for y in range(h):
        r=['.']*(x1-x0)
        for n,p in parts.items():
            if y<len(p):
                for i,c in enumerate(p[y]): r[X[n]-x0+i]=c
        rows.append(''.join(r))
    return x0, rows
