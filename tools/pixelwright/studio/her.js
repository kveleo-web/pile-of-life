// 1. run_script on "her", frame 0: her: loose waves, a headset, a face that has been up since five
const K='outline',P='warm.3',T='plum.2',A='red',B='screen.2',S='plum.3',PT='plum.6',PD='plum.4',TK='warm.0',TD='plum.5',AK='ink.0',AP='pink',BK='screen.1',KB='mood.0',BP='screen.3',PB='screen.4';
let ox=0,oy=0;
const C=(p,cl=1)=>{const n=Math.max(2,Math.floor(62/p.length)),L=p.length,o=[],g=i=>cl?p[(i+L)%L]:p[Math.max(0,Math.min(L-1,i))];
for(let i=0;i<(cl?L:L-1);i++)for(let j=0;j<n;j++){const t=j/n,a=g(i-1),b=g(i),c=g(i+1),d=g(i+2);o.push([0,1].map(q=>.5*(2*b[q]+(c[q]-a[q])*t+(2*a[q]-5*b[q]+4*c[q]-d[q])*t*t+(3*b[q]-a[q]-3*c[q]+d[q])*t*t*t)))}
if(!cl)o.push(p[L-1]);return o};
const O=q=>q.map(([x,y])=>[x+ox,y+oy]);
const M=(p,c,l)=>{const q=O(C(p));if(c)k.polygon(q,c);if(l)k.polygon(q,l,{filled:false})};
const L=(p,c)=>k.curve(O(p),c);
const on=(p,c,only)=>{const q=C(p);let a=1e9,b=-1e9,d=1e9,e=-1e9;q.forEach(([x,y])=>{a=Math.min(a,x);b=Math.max(b,x);d=Math.min(d,y);e=Math.max(e,y)});
for(let y=Math.floor(d);y<=e;y++)for(let x=Math.floor(a);x<=b;x++){let s=false;for(let i=0,j=q.length-1;i<q.length;j=i++){const [xi,yi]=q[i],[xj,yj]=q[j];if((yi>y)!=(yj>y)&&x<(xj-xi)*(y-yi)/(yj-yi)+xi)s=!s}if(s&&x+ox>=0&&y+oy>=0&&x+ox<640&&y+oy<290&&(!only||only.includes(k.get(x+ox,y+oy))))k.px(x+ox,y+oy,c)}};
const lk=(p,w,c,l)=>{const q=C(p,0),n=q.length-1,a=[],b=[];q.forEach(([x,y],i)=>{const u=q[Math.max(0,i-1)],v=q[Math.min(n,i+1)],d=Math.hypot(v[0]-u[0],v[1]-u[1])||1,r=w/2*Math.sin(Math.PI*Math.min(1,.12+.88*i/n));a.push([x-(v[1]-u[1])/d*r,y+(v[0]-u[0])/d*r]);b.push([x+(v[1]-u[1])/d*r,y-(v[0]-u[0])/d*r])});
let z=O(a.concat(b.reverse()));if(z.length>64)z=z.filter((_,i)=>i%2==0);k.polygon(z,c);if(l)k.polygon(z,l,{filled:false})};
const E=(x,y,rx,ry,c)=>k.ellipse(x+ox-rx,y+oy-ry,x+ox+rx,y+oy+ry,c,{filled:true});
const R=(x,y,w,h,c)=>k.rect(x+ox,y+oy,x+ox+w-1,y+oy+h-1,c,{filled:true});
k.rect(0,0,639,289,'transparent',{filled:true});
// ---- the start screen: 176x150, pupils at 64 and 112, y 84
const X=88,Y=84;
const eye=s=>[[X+s*11,Y+3],[X+s*16,Y-3],[X+s*24,Y-6],[X+s*33,Y-4],[X+s*39,Y+1],[X+s*33,Y+5],[X+s*24,Y+7],[X+s*16,Y+6]];
M([[30,150],[22,120],[16,96],[24,64],[36,36],[60,18],[88,12],[118,17],[142,36],[153,64],[160,96],[154,122],[146,150]],TK,K);
for(const [p,w,c] of [[[[40,50],[22,80],[30,108],[14,136],[24,150]],15,T],[[[48,44],[30,76],[38,104],[26,128],[34,150]],11,PT],[[[136,50],[154,80],[146,108],[162,134],[152,150]],15,T],[[[130,44],[148,78],[138,104],[150,130],[142,150]],10,TK]])lk(p,w,c,K);
R(72,120,34,30,P);on([[72,124],[106,118],[106,150],[88,150],[84,138]],K,[P]);
const F=[[46,74],[50,52],[66,40],[88,37],[110,40],[126,52],[131,74],[129,98],[120,120],[104,136],[88,141],[74,136],[57,120],[48,98]];
M(F,P,K);
on([[134,44],[118,60],[122,82],[117,98],[108,118],[94,134],[92,144],[136,144],[140,80]],PT,[P]);
on([[136,60],[126,74],[126,94],[118,112],[104,130],[98,144],[140,144]],T,[PT,P]);
on([[58,98],[70,106],[74,120],[66,126],[54,114]],PT,[P]);
on([[46,50],[88,36],[130,50],[130,62],[108,54],[88,50],[66,54],[47,66]],T,[P,PT]);
for(const s of[-1,1]){ on([[X+s*8,Y-6],[X+s*22,Y-13],[X+s*40,Y-7],[X+s*42,Y+2],[X+s*24,Y-4],[X+s*10,Y+2]],s<0?PT:T,[P,PT]);
 on([[X+s*11,Y+7],[X+s*24,Y+10],[X+s*37,Y+5],[X+s*34,Y+14],[X+s*22,Y+18],[X+s*13,Y+14]],s<0?PT:T,[P,PT]);
 L([[X+s*12,Y+12],[X+s*22,Y+17],[X+s*33,Y+13]],S);L([[X+s*17,Y+20],[X+s*26,Y+21]],s<0?PT:S);
 M(eye(s),'transparent');M(eye(s),null,K);
 L([[X+s*9,Y+4],[X+s*16,Y-4],[X+s*24,Y-7],[X+s*33,Y-5],[X+s*42,Y+1]],K);L([[X+s*10,Y+3],[X+s*16,Y-5],[X+s*24,Y-8],[X+s*34,Y-6],[X+s*43,Y]],K);L([[X+s*14,Y-9],[X+s*24,Y-12],[X+s*36,Y-8]],K);
 k.line(X+s*36,Y-5,X+s*41,Y-9,K);k.line(X+s*40,Y-1,X+s*45,Y-4,K)}
lk([[X-9,Y-16],[X-24,Y-20],[X-41,Y-11]],5,K);lk([[X+9,Y-22],[X+23,Y-25],[X+41,Y-14]],5,K);
on([[X+2,Y-8],[X+8,Y-2],[X+7,Y+14],[X+13,Y+25],[X+4,Y+30],[X+1,Y+20]],T,[P,PT]);L([[X+7,Y-4],[X+5,Y+10],[X+12,Y+23],[X+10,Y+28]],K);L([[X-8,Y+27],[X-9,Y+23],[X-6,Y+21]],K);L([[X-6,Y+29],[X-2,Y+28],[X+2,Y+31],[X+8,Y+28]],K);R(X-2,Y+14,3,7,P);
M([[X-15,Y+41],[X-5,Y+37],[X,Y+39],[X+5,Y+37],[X+15,Y+42],[X+5,Y+48],[X-6,Y+48]],A);on([[X,Y+36],[X+17,Y+41],[X+5,Y+50],[X+2,Y+42]],AK,[A]);L([[X-17,Y+41],[X-6,Y+42],[X+1,Y+41],[X+7,Y+42],[X+17,Y+43]],K);R(X-7,Y+44,7,1,AP);L([[X-6,Y+52],[X+1,Y+53],[X+7,Y+52]],S);
// hair over it: a parting that gave up, one piece in the way
for(const [p,w,c] of [[[[84,20],[58,32],[46,54],[47,82],[36,112],[44,140]],17,T],[[[80,18],[52,32],[38,58],[42,88],[28,116]],12,PT],[[[92,20],[120,30],[133,54],[131,84],[142,112],[134,142]],17,T],[[[96,18],[126,32],[142,60],[138,90],[150,118]],12,TK],[[[86,18],[72,30],[60,46],[54,66]],8,T],[[[90,18],[104,34],[114,50],[112,76],[118,92]],5,T]])lk(p,w,c,K);
for(const p of [[[78,22],[56,36],[45,62]],[[44,70],[38,96],[36,112]],[[98,23],[122,36],[135,60]],[[136,70],[140,96],[146,110]],[[62,34],[54,48],[51,62]]])L(p,K);
for(const p of [[[72,22],[50,36],[42,54]],[[41,84],[33,106]],[[104,22],[118,30]]])L(p,P);
L([[104,14],[112,4],[121,3]],K);L([[62,17],[54,8],[46,8]],K);L([[156,92],[166,96],[169,104]],K);L([[18,100],[8,106],[6,114]],K);
// the headset. it is Sunday
const band=[[30,74],[34,40],[58,14],[88,7],[118,14],[143,40],[147,74]];for(let d=0;d<5;d++)k.curve(O(band.map(([x,y])=>[x,y+d])),d==1?PD:K);
for(const s of[-1,1]){const x=X+s*60;M([[x-10,66],[x,60],[x+10,66],[x+11,84],[x+8,98],[x,102],[x-8,98],[x-11,84]],s<0?B:BK,K);M([[x-5,70],[x,67],[x+5,71],[x+6,82],[x+4,92],[x,95],[x-5,91],[x-6,82]],K,s<0?BP:B)}
L([[30,100],[34,122],[52,134],[66,130]],K);L([[31,100],[35,121],[52,133],[66,129]],K);L([[30,101],[33,123],[52,136],[66,132]],PD);M([[64,126],[72,124],[76,129],[72,134],[64,134]],K);R(67,127,4,2,PD);
R(26,70,2,2,A);
// somebody left her a note
{const n=O([[70,42],[90,40],[92,59],[73,61]]);k.polygon(n.map(([x,y])=>[x+2,y+2]),K);k.polygon(n,P);k.polygon(n,K,{filled:false});k.polygon(O([[71,43],[89,41],[89,45],[71,47]]),A);L([[74,51],[86,50]],K);L([[75,55],[83,54]],K)}
// ---- lids
ox=176;for(const s of[-1,1]){M(eye(s),PT,K);on([[X+s*9,Y-8],[X+s*42,Y-8],[X+s*42,Y],[X+s*24,Y+1],[X+s*9,Y+2]],T,[PT]);const q=[[X+s*9,Y+4],[X+s*22,Y+8],[X+s*33,Y+6],[X+s*42,Y+1]];L(q,K);L(q.map(([x,y])=>[x,y-1]),K);for(const a of[17,24,31])k.line(ox+X+s*a,Y+8,ox+X+s*(a+1),Y+11,K)}
// ---- iris 15x15
ox=352;k.disc(359,7,7,K);k.disc(359,7,6,B);k.disc(359,8,5,BP);k.disc(359,6,5,B);for(let a=0;a<12;a++)k.line(359,7,359+5.6*Math.cos(a*.5236),7+5.6*Math.sin(a*.5236),BK);k.disc(359,7,3,K);k.rect(355,3,358,5,P,{filled:true});k.rect(361,10,362,10,P)

// 2. run_script on "her", frame 0: her again, simpler: one dark shape of hair, a natural face, less screentone
const K='outline',P='warm.3',T='plum.2',A='red',B='screen.2',S='plum.3',PT='plum.6',PD='plum.4',TK='warm.0',TD='plum.5',AK='ink.0',AP='pink',BK='screen.1',KB='mood.0',BP='screen.3';
let ox=0,oy=0;
const C=(p,cl=1)=>{const n=Math.max(2,Math.floor(62/p.length)),L=p.length,o=[],g=i=>cl?p[(i+L)%L]:p[Math.max(0,Math.min(L-1,i))];for(let i=0;i<(cl?L:L-1);i++)for(let j=0;j<n;j++){const t=j/n,a=g(i-1),b=g(i),c=g(i+1),d=g(i+2);o.push([0,1].map(q=>.5*(2*b[q]+(c[q]-a[q])*t+(2*a[q]-5*b[q]+4*c[q]-d[q])*t*t+(3*b[q]-a[q]-3*c[q]+d[q])*t*t*t)))}if(!cl)o.push(p[L-1]);return o};
const O=q=>q.map(([x,y])=>[x+ox,y+oy]);
const M=(p,c,l)=>{const q=O(C(p));if(c)k.polygon(q,c);if(l)k.polygon(q,l,{filled:false})};
const L=(p,c)=>k.curve(O(p),c);
const on=(p,c,only)=>{const q=C(p);let d=1e9,e=-1e9;q.forEach(([x,y])=>{d=Math.min(d,y);e=Math.max(e,y)});for(let y=Math.max(0,Math.floor(d));y<=e&&y<150;y++){const h=[];for(let i=0,j=q.length-1;i<q.length;j=i++){const [a,b]=q[i],[u,v]=q[j];if((b>y)!=(v>y))h.push((u-a)*(y-b)/(v-b)+a)}h.sort((a,b)=>a-b);for(let i=0;i+1<h.length;i+=2){let s=-1;for(let x=Math.max(0,Math.ceil(h[i]));x<=h[i+1]+1;x++){const ok=x<=h[i+1]&&only.includes(k.get(x+ox,y+oy));if(ok&&s<0)s=x;if(!ok&&s>=0){k.line(s+ox,y+oy,x-1+ox,y+oy,c);s=-1}}}}};
const lk=(p,w,c,l)=>{const q=C(p,0),n=q.length-1,a=[],b=[];q.forEach(([x,y],i)=>{if(i%2&&i<n)return;const u=q[Math.max(0,i-1)],v=q[Math.min(n,i+1)],d=Math.hypot(v[0]-u[0],v[1]-u[1])||1,r=w/2*Math.sin(Math.PI*Math.min(1,.12+.88*i/n));a.push([x-(v[1]-u[1])/d*r,y+(v[0]-u[0])/d*r]);b.push([x+(v[1]-u[1])/d*r,y-(v[0]-u[0])/d*r])});const z=O(a.concat(b.reverse()).slice(0,64));k.polygon(z,c);if(l)k.polygon(z,l,{filled:false})};
const R=(x,y,w,h,c)=>k.rect(x+ox,y+oy,x+ox+w-1,y+oy+h-1,c,{filled:true});
k.rect(0,0,639,151,'transparent',{filled:true});
const X=88,Y=84,sk=[P,PT,T];
const eye=s=>[[X+s*10,Y+3],[X+s*14,Y-3],[X+s*21,Y-6],[X+s*28,Y-4],[X+s*34,Y+1],[X+s*28,Y+5],[X+s*21,Y+6],[X+s*14,Y+5]];
// hair behind, shoulders
M([[42,146],[30,138],[34,118],[26,98],[33,74],[36,48],[54,26],[88,16],[122,26],[140,48],[143,74],[151,98],[142,118],[147,138],[134,146]],K);
lk([[40,120],[30,134],[18,140]],8,K);lk([[136,120],[147,134],[159,138]],8,K);
k.polygon([[10,150],[22,141],[62,132],[114,132],[154,141],[166,150]],K);k.polygon([[56,150],[72,130],[104,130],[120,150]],P);
R(74,116,29,34,P);on([[72,126],[88,136],[106,122],[108,140],[96,150],[82,148],[74,138]],T,[P]);
k.polygon([[66,133],[74,129],[86,150],[62,150]],P);k.polygon([[66,133],[74,129],[86,150],[62,150]],K,{filled:false});k.polygon([[110,133],[102,129],[92,150],[114,150]],PT);k.polygon([[110,133],[102,129],[92,150],[114,150]],K,{filled:false});
// face
M([[50,72],[53,50],[68,38],[88,35],[108,38],[123,50],[126,72],[124,96],[117,114],[105,128],[94,136],[82,136],[71,128],[59,114],[52,96]],P,K);
on([[130,46],[116,60],[118,84],[113,102],[104,118],[94,130],[92,140],[130,140],[136,90]],PT,[P]);
on([[132,56],[122,74],[121,92],[114,110],[104,124],[98,138],[134,138]],T,[PT,P]);
on([[X+3,Y-10],[X+7,Y],[X+5,Y+14],[X+10,Y+24],[X+3,Y+28],[X+1,Y+12]],T,[P]);
L([[X+5,Y+2],[X+5,Y+13],[X+10,Y+22],[X+9,Y+26]],K);L([[X-8,Y+25],[X-8,Y+22],[X-6,Y+20]],K);L([[X-5,Y+27],[X-1,Y+27],[X+2,Y+28],[X+6,Y+27]],K);
for(const s of[-1,1]){
 on([[X+s*9,Y-2],[X+s*21,Y-12],[X+s*35,Y-3],[X+s*21,Y-5]],s<0?PT:T,sk);
 on([[X+s*11,Y+7],[X+s*21,Y+9],[X+s*32,Y+5],[X+s*28,Y+12],[X+s*20,Y+14],[X+s*13,Y+11]],s<0?PT:T,sk);
 L([[X+s*12,Y+11],[X+s*20,Y+14],[X+s*29,Y+11]],s<0?S:K);
 M(eye(s),'transparent');M(eye(s),null,K);
 for(const d of[0,1])L([[X+s*8,Y+4],[X+s*14,Y-4-d],[X+s*21,Y-7-d],[X+s*29,Y-5-d],[X+s*37,Y-d]],K);
 L([[X+s*12,Y-9],[X+s*21,Y-12],[X+s*32,Y-8]],s<0?S:K);
 k.line(X+s*32,Y-4,X+s*38,Y-7,K);k.line(X+s*28,Y-7,X+s*33,Y-10,K)}
lk([[X-8,Y-15],[X-20,Y-19],[X-35,Y-12]],5,K);lk([[X+8,Y-20],[X+20,Y-23],[X+35,Y-14]],5,K);
// mouth: closed, level, nearly fine
M([[X-13,Y+38],[X-5,Y+35],[X,Y+36],[X+5,Y+35],[X+13,Y+38],[X+5,Y+43],[X-5,Y+43]],A);on([[X+4,Y+33],[X+15,Y+37],[X+6,Y+45]],AK,[A]);L([[X-15,Y+37],[X-6,Y+39],[X,Y+38],[X+6,Y+39],[X+15,Y+39]],K);R(X-6,Y+41,5,1,P);L([[X-6,Y+47],[X,Y+48],[X+6,Y+47]],S);
// hair in front: a side parting, waves, one piece in the way
M([[100,20],[80,20],[56,32],[42,56],[40,84],[46,104],[42,120],[52,112],[54,92],[50,76],[58,58],[74,46],[94,36],[104,30]],K);
M([[98,20],[118,28],[134,50],[138,80],[130,102],[136,122],[124,110],[122,90],[127,72],[118,52],[106,40],[98,34]],K);
lk([[98,28],[88,42],[66,54],[56,70]],9,K);lk([[100,28],[112,44],[116,60],[112,76],[117,90]],4,K);
for(const [p,c] of [[[[94,24],[70,32],[52,50],[46,72]],T],[[[92,29],[72,38],[57,54]],T],[[[46,86],[50,102],[44,118],[36,130]],T],[[[38,70],[33,92],[38,110],[34,128]],T],[[[106,25],[122,38],[131,56]],T],[[[133,80],[128,100],[134,116],[142,130]],T],[[[142,78],[146,98],[139,116]],T]]){L(p,c)}
for(const p of [[[80,27],[62,38],[50,55]],[[41,76],[42,92],[46,102]]])lk(p,3,T);
L([[108,18],[114,8],[123,7]],K);L([[62,24],[54,14],[46,15]],K);
// the headset. it is Sunday
const band=[[34,72],[37,42],[58,17],[88,10],[118,17],[139,42],[142,72]];for(let d=0;d<6;d++)k.curve(O(band.map(([x,y])=>[x,y+d])),d==2||d==3?P:K);
for(const s of[-1,1]){const x=X+s*54,r=(a,b,c)=>k.ellipse(x-a,83-b,x+a,83+b,c,{filled:true});r(11,18,K);r(10,17,s<0?B:BK);r(6,12,K);r(5,11,s<0?BP:B);r(3,8,K)}
for(const d of[0,1])L([[33,102],[40,120],[56,130],[70,126]],K);M([[68,122],[75,120],[79,124],[76,129],[69,129]],K);R(71,122,4,1,P);R(33,80,2,2,A);
// lids
ox=176;for(const s of[-1,1]){M(eye(s),P,K);on([[X+s*8,Y-8],[X+s*37,Y-8],[X+s*36,Y-1],[X+s*21,Y],[X+s*9,Y+2]],T,[P]);const q=[[X+s*8,Y+4],[X+s*20,Y+7],[X+s*29,Y+5],[X+s*36,Y+1]];L(q,K);L(q.map(([x,y])=>[x,y-1]),K);for(const a of[15,21,27])k.line(ox+X+s*a,Y+7,ox+X+s*(a+1),Y+9,K)}
// iris
ox=352;k.disc(359,7,6,K);k.disc(359,7,5,B);k.disc(359,7,3,K);k.rect(355,3,357,5,P,{filled:true});k.line(361,10,362,9,BP)

// 3. run_script on "her", frame 0: her in the mirror, twice: at the screen, and at you
const K='outline',P='warm.3',T='plum.2',A='red',B='screen.2',S='plum.3',PT='plum.6',AK='ink.0',BK='screen.1',KB='mood.0',BP='screen.3';
let ox=0,oy=0,W=94;
const C=(p,cl=1)=>{const n=Math.max(2,Math.floor(62/p.length)),L=p.length,o=[],g=i=>cl?p[(i+L)%L]:p[Math.max(0,Math.min(L-1,i))];for(let i=0;i<(cl?L:L-1);i++)for(let j=0;j<n;j++){const t=j/n,a=g(i-1),b=g(i),c=g(i+1),d=g(i+2);o.push([0,1].map(q=>.5*(2*b[q]+(c[q]-a[q])*t+(2*a[q]-5*b[q]+4*c[q]-d[q])*t*t+(3*b[q]-a[q]-3*c[q]+d[q])*t*t*t)))}if(!cl)o.push(p[L-1]);return o};
const O=q=>q.map(([x,y])=>[Math.max(ox,Math.min(ox+W-1,x+ox)),y+oy]);
const M=(p,c,l)=>{const q=O(C(p));if(c)k.polygon(q,c);if(l)k.polygon(q,l,{filled:false})};
const Q=(p,c,l)=>{const q=O(p);if(c)k.polygon(q,c);if(l)k.polygon(q,l,{filled:false})};
const L=(p,c)=>k.curve(O(p),c);
const R=(x,y,w,h,c)=>k.rect(x+ox,y+oy,x+ox+w-1,y+oy+h-1,c,{filled:true});
const st=(x,y,r,m)=>r.forEach((s,j)=>[...s].forEach((c,i)=>{if(m[c])k.px(x+i+ox,y+j+oy,m[c])}));
k.rect(0,152,639,289,'transparent',{filled:true});
// the mirror is 94x282: glass on top (rows 0-196), the desk below. top 0..137 sits at y 152 is too short, so each look is drawn in two halves
const draw=(look,part)=>{ox=part*100+look*200;oy=152-part*140;const cut=()=>{};
 R(0,part*140,94,part?142:138,K);
 // light from the screen, from the right: three clean steps
 k.gradient({colors:[K,KB,BK],direction:'right',stops:[34,72],transition:0,area:{from:[ox,152],to:[ox+93,289]}});
 // chair
 M([[14,250],[12,180],[18,142],[34,130],[62,130],[76,142],[82,180],[80,250]],K,T);
 // blazer, shirt, arms down to the desk
 M([[20,250],[22,170],[30,150],[42,142],[54,142],[66,150],[73,170],[74,250]],A,K);
 Q([[40,141],[56,141],[48,176]],P,K);
 for(const s of[-1,1])Q([[48+s*8,140],[48+s*16,150],[48+s*11,156],[48+s*13,161],[48,186]],s<0?A:AK,K);
 L([[31,158],[30,178],[34,198]],K);L([[65,158],[66,178],[62,198]],K);
 L([[43,146],[46,166],[47,178]],B);L([[53,146],[50,166],[48,178]],B);R(43,178,10,13,K);R(44,179,8,11,P);R(46,181,4,4,T);R(45,187,6,1,A);
 Q([[43,122],[54,122],[56,142],[48,152],[40,142]],P);R(48,126,8,9,T);L([[42,124],[42,138],[39,143]],K);L([[55,124],[55,138],[57,143]],K);
 if(look){ // she's looking at you
  M([[25,128],[21,108],[27,88],[38,76],[52,75],[65,84],[72,106],[70,130],[62,136],[34,136]],K);
  M([[33,100],[36,86],[48,81],[60,86],[63,100],[61,114],[53,126],[43,126],[35,114]],P,K);
  Q([[55,86],[62,96],[60,114],[52,125],[56,110],[57,98]],PT);R(49,104,2,8,T);
  for(const x of[37,51])st(x,99,['.KKKKKK.','KPPKKPPK','.PPKKPP.','..TTTT..'],{K,P,T});L([[37,95],[44,94]],K);L([[52,93],[59,95]],K);
  R(46,112,5,1,K);R(43,118,11,1,K);R(45,119,7,2,A);
  M([[52,76],[38,80],[29,96],[31,116],[25,134],[21,120],[22,96],[32,78]],K);M([[52,76],[64,86],[67,102],[65,118],[72,134],[75,116],[71,92],[62,78]],K);Q([[52,77],[40,84],[34,96],[36,88],[44,79]],K);
  L([[46,79],[34,88],[28,104]],T);L([[60,82],[68,98],[69,114]],T);
  L([[24,98],[28,80],[47,70],[66,80],[71,98]],P);R(21,96,6,14,B);R(68,96,6,14,BP);for(const e of[[20,95,8,16],[67,95,8,16]])k.rect(e[0]+ox,e[1]+oy,e[0]+e[2]-1+ox,e[1]+e[3]-1+oy,K);L([[25,111],[31,121],[40,121]],K)
 }else{ // three quarters to the light
  M([[24,124],[22,102],[28,84],[42,75],[58,78],[68,90],[66,108],[60,130],[46,138],[30,136]],K);
  M([[52,88],[62,86],[69,96],[70,101],[74,107],[70,110],[70,118],[63,126],[54,122],[50,106]],P,K);
  Q([[52,92],[56,104],[56,118],[52,118],[50,104]],PT);st(61,99,['KKKKK','.PKKP','..TT.'],{K,P,T});L([[60,95],[67,95]],K);R(66,115,5,1,K);R(66,116,4,1,A);
  M([[62,80],[50,90],[49,108],[53,126],[44,136],[34,128],[36,96],[48,80]],K);L([[56,79],[42,92],[40,112],[44,130]],T);L([[36,86],[28,102],[30,122]],T);
  L([[44,72],[50,74],[54,86],[54,96]],P);R(48,96,10,14,B);k.rect(47+ox,95+oy,58+ox,110+oy,K);R(51,100,4,6,K);L([[55,111],[60,119],[66,118]],K)
 }
 // desk, hands on keys
 R(0,196,94,86,K);R(0,196,94,3,P);R(0,199,94,2,T);R(28,192,38,4,K);R(29,193,36,2,P);Q([[24,196],[25,188],[40,189],[42,195]],P,K);Q([[70,196],[69,188],[55,189],[53,195]],P,K);
 R(10,212,74,40,B);R(11,213,72,38,K);R(38,226,18,3,P);R(38,229,18,1,T);R(6,268,82,1,BK);
 // glass: two clean reflections
 for(let i=0;i<4;i++){k.line(ox+4+i,oy+70,ox+34+i,oy+6,i<3?B:K)}k.line(ox+12,oy+70,ox+42,oy+6,B);
 };
for(const l of[0,1])for(const p of[0,1])draw(l,p);
// tidy: each half keeps only its own rows

// 4. run_script on "her", frame 0: closed eyes, and a calmer iris
const K='outline',P='warm.3',T='plum.2',PT='plum.6',B='screen.2',BP='screen.3';
k.rect(0,0,639,289,'transparent',{filled:true});
const X=88,Y=84;const C=p=>{const n=8,L=p.length,o=[],g=i=>p[(i+L)%L];for(let i=0;i<L;i++)for(let j=0;j<n;j++){const t=j/n,a=g(i-1),b=g(i),c=g(i+1),d=g(i+2);o.push([0,1].map(q=>.5*(2*b[q]+(c[q]-a[q])*t+(2*a[q]-5*b[q]+4*c[q]-d[q])*t*t+(3*b[q]-a[q]-3*c[q]+d[q])*t*t*t)))}return o.slice(0,64)};
for(const s of[-1,1]){const q=C([[X+s*10,Y+3],[X+s*13,Y-5],[X+s*21,Y-10],[X+s*30,Y-8],[X+s*36,Y-1],[X+s*31,Y+6],[X+s*22,Y+9],[X+s*13,Y+7]]);
k.polygon(q,s<0?PT:T);for(const d of[0,1,2])k.curve([[X+s*10,Y+2+d],[X+s*15,Y+6+d],[X+s*22,Y+8+d],[X+s*30,Y+5+d],[X+s*36,Y-1+d]],K);
k.curve([[X+s*12,Y-7],[X+s*21,Y-12],[X+s*33,Y-8]],K);for(const a of[16,22,28])k.line(X+s*a,Y+9,X+s*(a+1),Y+12,K)}
k.disc(359,7,6,K);k.disc(359,7,5,B);k.disc(359,7,3,K);k.rect(355,3,357,5,P,{filled:true});k.line(361,10,362,9,BP)

// 5. run_script on "her", frame 0: brown eyes, not blue
const K='outline',T='plum.2';k.disc(359,7,6,K);k.disc(359,7,5,T);k.disc(359,8,4,T);for(const [x,y] of [[355,8],[357,11],[361,11],[363,8],[363,6],[361,3]])k.px(x,y,'plum.4');k.disc(359,7,3,K);k.rect(355,3,357,5,'warm.3',{filled:true});

