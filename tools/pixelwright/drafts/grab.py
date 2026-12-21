"""Find the last pixels_read reply whose header names `header` in the session transcript,
then slice it into assets/raw/pixelwright/<id>.txt by slots {id: (x, y, w, h)}."""
import json, sys, re
T='/root/.claude/projects/-home-user/434cf328-3be8-5a0d-86ae-1d61d5ff8013.jsonl'
D='/home/user/pile-of-life/assets/raw/pixelwright/'
def last_read(header):
    found=None
    for line in open(T):
        if header not in line: continue
        try: ev=json.loads(line)
        except: continue
        msg=ev.get('message',{}); c=msg.get('content')
        if not isinstance(c,list): continue
        for part in c:
            if part.get('type')!='tool_result': continue
            cc=part.get('content'); texts=[cc] if isinstance(cc,str) else [x.get('text','') for x in cc or [] if isinstance(x,dict)]
            for t in texts:
                if t.startswith('layer ') and header in t.split('\n')[0]: found=t
    return found
def parse(t):
    lines=t.split('\n'); m=re.search(r'(\d+)×(\d+) at \((\d+),(\d+)\)',lines[0])
    w,h,ox,oy=map(int,m.groups()); rows=[]; legend={}
    for l in lines[1:]:
        if l.startswith('rows in groups'): continue
        if l.startswith('legend'): continue
        mm=re.match(r'\s+(\S) = #\d+ #([0-9a-f]{6})',l)
        if mm: legend[mm.group(1)]=mm.group(2); continue
        if l.startswith('as pixels_write'): break
        r=l.replace('|','')
        if len(r)==w and len(rows)<h: rows.append(r)
    assert len(rows)==h,(len(rows),h)
    return ox,oy,rows,legend
def slice_to(header, slots, note):
    t=last_read(header); assert t, header
    ox,oy,rows,legend=parse(t)
    for id,(x,y,w,h) in slots.items():
        sub=[r[x-ox:x-ox+w] for r in rows[y-oy:y-oy+h]]
        used=sorted(set(''.join(sub))-{'.'})
        open(D+id+'.txt','w').write(f'# {note} slot x={x} y={y} w={w} h={h}\n'+'\n'.join(sub)+'\nlegend: '+' '.join(f'{c}={legend[c]}' for c in used)+'\n')
        print('dump',id,w,h)
