from pal import *
class G:
    def __init__(s,w,h): s.w,s.h=w,h; s.g=[['.']*w for _ in range(h)]
    def px(s,x,y,c):
        if 0<=x<s.w and 0<=y<s.h: s.g[y][x]=c
    def rect(s,x,y,w,h,c):
        for yy in range(y,y+h):
            for xx in range(x,x+w): s.px(xx,yy,c)
    def get(s,x,y): return s.g[y][x] if 0<=x<s.w and 0<=y<s.h else '.'
    def outline(s,c='a'):
        src=[r[:] for r in s.g]
        for y in range(s.h):
            for x in range(s.w):
                if src[y][x]=='.' and any(0<=x+dx<s.w and 0<=y+dy<s.h and src[y+dy][x+dx] not in '.'
                                          for dx,dy in ((1,0),(-1,0),(0,1),(0,-1))): s.g[y][x]=c
    def rows(s): return [''.join(r) for r in s.g]

def box(fw,fh,D,front,top,side,margin=1):
    """2:1 box: front face fw x fh, D depth steps (each +2 x, -1 y); 1px outline margin."""
    W=fw+2*D+2*margin; H=fh+D+2*margin; g=G(W,H); m=margin
    for i in range(D):                      # top face rows, from the back row down
        y=m+i; x0=m+2*(D-i)
        g.rect(x0-0,y,fw,1,top)
        g.rect(x0+fw-2*(D-i)+2*(D-i)-0,y,0,1,top)
    for i in range(D):
        y=m+i; x0=m+2*(D-i); g.rect(x0,y,fw,1,top)
    for j in range(fh):                     # right side face
        for i in range(D):
            x=m+fw+2*i; y=m+D+j-i
            g.rect(x,y,2,1,side)
    g.rect(m,m+D,fw,fh,front)
    return g

def carton(fw,fh,D,label=True,seed=0):
    g=box(fw,fh,D,'j','k','h'); m=1
    # tape: down the middle of the top face, over the front lip
    for i in range(D):
        y=m+i; x=m+2*(D-i)+fw//2-1; g.rect(x,y,3,1,'6')
    g.rect(m+fw//2-1,m+D,3,4,'6')
    g.rect(m,m+D,fw,1,'l') if False else None
    g.rect(m,m+D+fh-1,fw,1,'h')              # bottom edge in shade
    for i in range(D):                       # lit front-top edge
        pass
    g.rect(m,m+D,fw,1,'k')
    if label and fw>=22 and fh>=14:
        lx,ly=m+3,m+D+5; g.rect(lx,ly,11,7,'7'); g.rect(lx+1,ly+2,7,1,'4'); g.rect(lx+1,ly+4,5,1,'4')
    g.outline(); return g

def books(fw,spines,D=3):
    # a stack: each book a thin box, shifted a little, page edges on the right side
    n=len(spines); H=n*5+2; W=fw+2*D+6; g=G(W,H)
    offs=[0,2,1,3,0,2,1][:n]
    for i,(c,dc) in enumerate(spines):
        y=H-1-5*(i+1); x=1+offs[i]
        b=box(fw-offs[i]%2,4,0,c,c,c,0)
        g.rect(x,y,fw-offs[i]%2,4,c); g.rect(x,y+3,fw-offs[i]%2,1,dc)
        g.rect(x+fw-offs[i]%2,y,3,4,'l'); g.rect(x+fw-offs[i]%2,y+3,3,1,'6')   # page block
        g.rect(x+2,y+1,4,1,'A' if c!='A' else '7')                       # title band
        if i<n-1: g.rect(x,y,fw-offs[i]%2+3,0,'a')
    top_y=H-1-5*n; x=1+offs[n-1]
    g.outline()
    # separate the books with outline rows
    for i in range(1,n):
        y=H-1-5*i
        for xx in range(g.w):
            if g.get(xx,y-1)!='.' and g.get(xx,y)!='.': g.px(xx,y-1,'a') if False else None
    return g

def bottle(w,h,body,dark,cap='4'):
    g=G(w+2,h+2); m=1; cx=m+w//2
    nw=max(4,w//2); g.rect(cx-nw//2,m,nw,4,cap); g.rect(cx-nw//2,m+3,nw,1,'3')
    g.rect(cx-nw//2+1,m+4,nw-2,2,body)
    g.rect(m,m+6,w,h-6,body); g.rect(m+w-3,m+6,3,h-6,dark)      # shade on the right
    g.rect(m+1,m+7,1,h-10,'7')                                   # highlight
    g.rect(m,m+h-9,w,5,'6'); g.rect(m+w-3,m+h-9,3,5,'5'); g.rect(m+2,m+h-7,w-6,1,'4')
    g.px(m,m+6,'.'); g.px(m+w-1,m+6,'.')
    g.outline(); return g

def bag(w,h,body,dark,lite):
    g=G(w+2,h+2); m=1
    hx=m+w//2-5
    for (x,y) in [(hx,m+5),(hx,m+4),(hx,m+3),(hx+1,m+2),(hx+2,m+1),(hx+3,m+1),(hx+4,m+1),(hx+5,m+1),(hx+6,m+1),(hx+7,m+2),(hx+8,m+3),(hx+8,m+4),(hx+8,m+5)]:
        g.px(x,y,'a')
    g.rect(m,m+6,w,h-6,body); g.rect(m,m+6,w,2,lite); g.rect(m,m+8,w,1,dark)
    g.rect(m+w-4,m+9,4,h-9,dark)                                 # gusset in shade
    g.rect(m+3,m+12,7,5,'7'); g.rect(m+4,m+14,5,1,body)          # shop tag
    g.outline(); return g

P={}
P['prop_carton_a']=carton(30,18,4)
P['prop_carton_b']=carton(22,14,3)
P['prop_carton_c']=carton(36,22,5)
P['prop_books_a']=books(22,[('e','w'),('r','3'),('I','i'),('A','Q')])
P['prop_books_b']=books(18,[('p','4'),('e','w'),('I','i'),('r','3'),('A','Q')])
P['prop_bottle_a']=bottle(10,24,'p','4')
P['prop_bottle_b']=bottle(12,20,'y','e','5')
P['prop_bag_a']=bag(24,26,'r','3','p')
P['prop_bag_b']=bag(22,24,'A','Q','7')
if __name__=='__main__':
    sheet([sprite(g.rows()) for g in P.values()],path='props.png',S=6)
    for k,g in P.items(): print(k,g.w,g.h)
