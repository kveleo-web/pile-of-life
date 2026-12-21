from pal import *
from props import G
def ell(g,cx,cy,rx,ry,c,cond=None):
    for y in range(g.h):
        for x in range(g.w):
            if ((x-cx)/rx)**2+((y-cy)/ry)**2<=1.0 and (cond is None or cond(x,y)): g.px(x,y,c)
def bust(hair,hd,top,td,style,prop=None,W=44,H=52):
    g=G(W,H); cx=21.5
    # back hair
    if style=='long': ell(g,cx,17,12,13,hair); g.rect(10,17,24,22,hair)
    if style=='bob':  ell(g,cx,16,12,12,hair); g.rect(10,16,24,12,hair)
    if style=='bun':  ell(g,cx,3,5,4,hair); ell(g,cx,15,11,11,hair)
    if style=='short':ell(g,cx,14,11,10,hair)
    # shoulders and top
    ell(g,cx,46,21,16,top,lambda x,y:y>=33)
    g.rect(1,42,W-2,H-42,top)
    ell(g,cx,46,21,16,td,lambda x,y:y>=33 and x>=cx+10)
    g.rect(int(cx+12),42,W-int(cx+12)-1,H-42,td)
    # neck
    g.rect(18,26,8,9,'l'); g.rect(23,26,3,9,'j'); g.rect(18,33,8,2,'j')
    # collar
    for i in range(4): g.px(17+i,33+i,'7' if top!='7' else '6'); g.px(26-i,33+i,'7' if top!='7' else '6')
    # face
    ell(g,cx,17,8.5,10.5,'l')
    ell(g,cx,17,8.5,10.5,'j',lambda x,y:x>=cx+5)
    # fringe
    if style in('long','bob'): ell(g,cx,8,10,5.5,hair,lambda x,y:y<=11); g.rect(13,8,2,8,hair)
    if style=='bun': ell(g,cx,8,9,4.5,hair,lambda x,y:y<=9)
    if style=='short': ell(g,cx,8,10,5,hair,lambda x,y:y<=10); g.rect(13,8,2,5,hair); g.rect(29,8,2,5,hair)
    for y in range(g.h):                 # hair in shade on the side away from the light
        for x in range(g.w):
            if g.get(x,y)==hair and (x>=cx+7 or (y>=20 and x>=cx+5)): g.px(x,y,hd)
    for x,y in ((15,7),(16,6),(17,6),(18,5)): 
        if g.get(x,y)==hair and hair not in '01': g.px(x,y,'l' if hair=='k' else 'j')   # a sheen
    # features
    g.rect(17,17,2,2,'a'); g.rect(24,17,2,2,'a'); g.px(17,17,'2'); 
    g.rect(16,15,3,1,hd); g.rect(24,15,3,1,hd)
    g.px(21,20,'j'); g.px(22,21,'j')
    g.rect(19,23,4,1,'h')
    g.px(15,21,'k'); g.px(27,21,'k')
    if prop=='phone':  # holding a phone up beside the face, the screen glow toward her
        g.rect(31,24,8,13,'a'); g.rect(32,25,6,11,'1'); g.rect(33,26,4,9,'y')
        g.rect(30,32,3,8,'l'); g.rect(30,36,10,4,'l'); g.rect(36,36,4,4,'j'); g.rect(33,33,1,1,'l'); g.rect(33,31,1,1,'l')
    if prop=='mug':
        g.rect(4,38,10,10,'7'); g.rect(10,38,4,10,'6'); g.rect(14,40,2,1,'7'); g.rect(15,41,1,4,'6'); g.rect(14,44,2,1,'6')
        g.rect(5,40,6,2,'r')
        g.rect(3,46,14,6,'l'); g.rect(12,46,5,6,'j')
    g.outline()
    return g
P={}
P['clip_person_a']=bust('h','u' if False else 'h','6','5','long')
P['clip_person_b']=bust('0','1','w','q','short','phone')
P['clip_person_c']=bust('k','j','A','Q','bob')
P['clip_person_d']=bust('1','0','I','i','bun','mug')
if __name__=='__main__':
    bgs=[(47,91,234),(229,56,59),(15,163,127),(255,122,182)]
    from PIL import Image
    ims=[]
    for (k,g),bg in zip(P.items(),bgs):
        im=Image.new('RGBA',(g.w+8,g.h),bg+(255,)); im.alpha_composite(sprite(g.rows()),(4,0)); ims.append(im)
    sheet(ims,path='people.png',S=6)
