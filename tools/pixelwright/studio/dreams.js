// 1. run_script on "dreams", frame all: coffee, the lift, one drink, the last tram, Sunday lunch
const K='outline',P='warm.3',T='plum.2',A='red',B='screen.2',S='plum.3',PT='plum.6',PD='plum.4',TK='warm.0',TD='plum.5',AK='ink.0',AP='pink',BK='screen.1',KB='mood.0',BP='screen.3',PB='screen.4';
const F=f.frame,W=284,H=86;let ox=0,oy=0;
const cl=(v,a,b)=>Math.max(a,Math.min(b,v)),O=q=>q.map(([x,y])=>[cl(x,0,W-1)+ox,cl(y,0,H-1)+oy]);
const C=p=>{const n=Math.max(2,Math.floor(62/p.length)),L=p.length,o=[],g=i=>p[(i+L)%L];for(let i=0;i<L;i++)for(let j=0;j<n;j++){const t=j/n,a=g(i-1),b=g(i),c=g(i+1),d=g(i+2);o.push([0,1].map(q=>.5*(2*b[q]+(c[q]-a[q])*t+(2*a[q]-5*b[q]+4*c[q]-d[q])*t*t+(3*b[q]-a[q]-3*c[q]+d[q])*t*t*t)))}return o};
const M=(p,c,l)=>{const q=O(C(p));if(c)k.polygon(q,c);if(l)k.polygon(q,l,{filled:false})};
const Q=(p,c,l)=>{const q=O(p);if(c)k.polygon(q,c);if(l)k.polygon(q,l,{filled:false})};
const L=(p,c)=>k.curve(O(p),c);
const R=(x,y,w,h,c)=>{const a=Math.max(0,x),b=Math.min(W-1,x+w-1),d=Math.max(0,y),e=Math.min(H-1,y+h-1);if(a<=b&&d<=e)k.rect(a+ox,d+oy,b+ox,e+oy,c,{filled:true})};
const X=(x,y,w,h,c,l=K)=>{R(x,y,w,h,l);R(x+1,y+1,w-2,h-2,c)};
const E=(x,y,r,c)=>k.disc(x+ox,y+oy,r,c);
const G=(cs,dir,a)=>k.gradient({colors:cs,direction:dir,transition:0,area:{from:[ox+a[0],oy+a[1]],to:[ox+a[2],oy+a[3]]}});
const her=(x=60)=>{ // from behind: loose hair, the good jacket
 M([[x-44,92],[x-38,72],[x-14,62],[x+14,62],[x+38,72],[x+44,92]],A,K);Q([[x+12,63],[x+34,70],[x+43,85],[x+16,85]],AK);L([[x-26,72],[x-28,85]],K);L([[x+27,72],[x+29,85]],K);
 M([[x-20,40],[x-18,22],[x,12],[x+18,22],[x+20,40],[x+25,58],[x+19,70],[x+8,66],[x,71],[x-9,66],[x-19,70],[x-26,58]],K,P);
 for(const [a,b] of[[-3,-20],[-1,-10],[2,3],[4,12]])L([[x+a,18],[x+b*.9,36],[x+b*1.05,54],[x+b*.9,64]],T);L([[x-14,26],[x-19,42],[x-20,56]],S)};
const row=r=>{oy=r*86;ox=0;k.rect(0,oy,567,oy+85,'transparent',{filled:true})},front=()=>{ox=284};
const cup=(x,y,c)=>{X(x,y,14,13,c);R(x+1,y+1,12,2,K);R(x+10,y+4,3,8,c==P?PT:AK);R(x+14,y+3,4,7,K);R(x+14,y+5,2,3,c)};
const steam=(x,y,g)=>{for(const q of[0,6]){const s=g?2:-2;L([[x+q,y],[x+q+s,y-4],[x+q-s,y-9],[x+q+s/2,y-14]],P)}};
// 1 the kitchen
row(0);R(0,0,W,H,P);for(let y=22;y<62;y+=10)R(0,y,W,1,PT);for(let x=6;x<W;x+=20)R(x,18,1,44,PT);
for(let x=2;x<W;x+=48){X(x,-1,46,18,B);R(x+36,8,5,2,P);R(x+40,1,5,14,BK)}R(0,16,W,2,K);
R(0,62,W,1,K);R(0,63,W,23,PT);
X(100,22,40,42,T);R(101,23,38,9,A);R(104,26,14,3,P);E(133,27,2,F?P:K);R(106,37,28,20,K);R(116,37,8,5,TK);R(119,42,2,6,P);R(106,57,28,3,P);
X(238,24,30,24,P);R(238,24,30,7,A);for(let i=0;i<3;i++)R(242,34+i*4,22-i*5,1,K);
front();R(0,74,W,12,K);R(0,74,W,3,P);her();cup(110,62,A);cup(133,62,P);steam(114,59,F);steam(137,59,1-F);
Q([[242,54],[249,46],[256,54]],P,K);X(242,53,15,22,P);R(244,60,11,7,B);
// 2 the lift
row(1);G([T,TD,PT,TD],'right',[0,0,283,85]);for(const x of[94,141,188,236])R(x,0,1,H,K);R(142,0,1,H,P);R(47,0,1,H,K);
R(0,56,W,2,K);R(0,50,W,5,P);R(0,53,W,2,T);
X(106,3,70,21,K,P);const seg=(x,n,c)=>{const g={3:['####','...#','...#','####','...#','...#','####'],4:['#..#','#..#','#..#','####','...#','...#','...#']}[n];g.forEach((r,j)=>[...r].forEach((q,i)=>{if(q=='#')R(x+i*2,6+j*2,2,2,c)}))};
seg(116,3,F?TK:A);seg(156,4,F?A:TK);for(let i=0;i<3;i++)R(133+i*6,12,3,3,P);
X(246,10,24,62,P);R(263,11,6,60,PT);for(let i=0;i<5;i++){E(255,18+i*11,4,K);E(255,18+i*11,3,i==4?A:PT)}
front();R(0,72,W,14,K);R(0,72,W,2,P);her();
// 3 one drink
row(2);R(0,0,W,H,K);R(84,6,200,58,BK);const bt=[A,P,TK,B,P,AK,PT,BP];
[34,62].forEach((y,r)=>{R(84,y,200,3,P);R(84,y+3,200,2,T);let i=r*3;for(let x=90;x<276;x+=13+(i%3)*2,i++){const c=bt[i%8],h=12+(i*5)%6;if(i%5==4)continue;R(x,y-h,8,h,c);R(x+2,y-h-5,4,5,c);R(x+2,y-h-6,4,2,K);R(x+1,y-h+4,6,4,c==P?A:P);R(x+7,y-h,1,h,K)}});
for(const [x,q] of[[112,F],[262,1-F]]){R(x,0,1,8,P);Q([[x-13,18],[x+13,18],[x+6,8],[x-6,8]],A,K);R(x-9,18,19,2,q?P:PT)}
front();R(0,74,W,12,K);R(0,73,W,3,P);her();
for(const [x,c] of[[108,A],[136,B]]){Q([[x,52],[x+20,52],[x+11,64],[x+9,64]],P,K);Q([[x+4,55],[x+16,55],[x+10,62]],c);R(x+9,64,2,8,P);R(x+4,71,12,2,P)}
E(120,55,2,AK);
// 4 the last tram
row(3);R(0,0,W,H,T);const wx=[4,98,192];
for(const x of wx){X(x,10,88,44,K,P);R(x+2,12,84,40,KB)}
for(const x0 of wx)for(let i=0;i<7;i++){const x=x0+3+((i*13-F*5+90)%80),w=9,h=12+(i*7+x0)%22;const a=Math.max(x,x0+3),b=Math.min(x+w,x0+85);if(b>a){R(a,51-h,b-a,h+1,K);for(let y=54-h;y<49;y+=6)if((y+i+x0)%4&&b-a>6)R(a+2,y,2,3,P),(i+y)%3||R(a+5,y,2,3,A)}}
R(0,0,W,8,P);R(0,8,W,1,K);for(let i=0;i<9;i++)R(6+i*32,2,24,4,[A,B,PT][i%3]);
R(0,56,W,3,P);R(0,59,W,1,K);for(const x of[20,114,232]){L([[x+F,8],[x+2-F*3,20]],K);X(x-4+F,20,11,10,P);R(x-1+F,23,5,4,T)}
front();her();R(120,0,7,H,K);R(121,0,5,H,P);R(124,0,2,H,PT);M([[136,95],[138,76],[150,71],[230,71],[242,76],[244,95]],A,K);for(let x=150;x<236;x+=12)L([[x,78],[x+4,82]],AK);R(142,74,96,1,P);
// 5 Sunday lunch
row(4);R(0,0,W,H,P);for(let i=0;i<13;i++)for(let j=0;j<4;j++){const x=90+i*17,y=8+j*18+(i%2)*9;E(x,y,2,AP);R(x,y+3,1,3,B)}
X(96,2,48,46,P);R(99,5,42,40,BP);R(99,30,42,15,B);M([[108,16],[116,12],[126,14],[130,18],[118,20]],P);R(119,5,2,40,P);R(99,24,42,2,P);Q([[97,3],[111,3],[107+F,24],[98,42]],A,K);Q([[143,3],[129,3],[133+F,24],[142,42]],A,K);R(92,47,56,4,P);R(92,51,56,1,K);R(92,46,56,1,K);
for(const [x,y] of[[250,14],[268,32],[250,50]]){E(x,y,9,K);E(x,y,8,P);E(x,y,5,B);E(x,y,3,P)}
front();R(0,72,W,14,P);R(0,71,W,1,K);for(let x=0;x<W;x+=14){R(x,72,7,7,A);R(x+7,79,7,7,A)}her();
k.ellipse(108+ox,66+oy,156+ox,79+oy,K,{filled:true});k.ellipse(109+ox,66+oy,155+ox,77+oy,P,{filled:true});M([[116,72],[118,60],[131,54],[145,59],[148,70],[132,75]],TK,K);M([[119,66],[122,59],[131,56],[140,59],[130,63]],T);L([[146,64],[153,57]],P);E(154,56,2,P);for(const x of[114,122,150]){E(x,73,3,K);E(x,73,2,TD)}
X(246,56,15,19,B);R(256,57,4,17,BK);for(const [x,y,c] of[[247,44,A],[256,40,AP],[264,46,A],[254,50,P]]){L([[x,y+3],[253,57]],K);E(x,y,5,K);E(x,y,4,c);E(x,y,1,K)}steam(128,52,F)

// 2. run_script on "dreams", frame all: the sea, the speech, a Tuesday, and nobody at all
const K='outline',P='warm.3',T='plum.2',A='red',B='screen.2',S='plum.3',PT='plum.6',PD='plum.4',TK='warm.0',TD='plum.5',AK='ink.0',AP='pink',BK='screen.1',KB='mood.0',BP='screen.3',PB='screen.4';
const F=f.frame,W=284,H=86;let ox=0,oy=0;
const cl=(v,a,b)=>Math.max(a,Math.min(b,v)),O=q=>q.map(([x,y])=>[cl(x,0,W-1)+ox,cl(y,0,H-1)+oy]);
const C=p=>{const n=Math.max(2,Math.floor(62/p.length)),L=p.length,o=[],g=i=>p[(i+L)%L];for(let i=0;i<L;i++)for(let j=0;j<n;j++){const t=j/n,a=g(i-1),b=g(i),c=g(i+1),d=g(i+2);o.push([0,1].map(q=>.5*(2*b[q]+(c[q]-a[q])*t+(2*a[q]-5*b[q]+4*c[q]-d[q])*t*t+(3*b[q]-a[q]-3*c[q]+d[q])*t*t*t)))}return o};
const M=(p,c,l)=>{const q=O(C(p));if(c)k.polygon(q,c);if(l)k.polygon(q,l,{filled:false})};
const Q=(p,c,l)=>{const q=O(p);if(c)k.polygon(q,c);if(l)k.polygon(q,l,{filled:false})};
const L=(p,c)=>k.curve(O(p),c);
const R=(x,y,w,h,c)=>{const a=Math.max(0,x),b=Math.min(W-1,x+w-1),d=Math.max(0,y),e=Math.min(H-1,y+h-1);if(a<=b&&d<=e)k.rect(a+ox,d+oy,b+ox,e+oy,c,{filled:true})};
const X=(x,y,w,h,c,l=K)=>{R(x,y,w,h,l);R(x+1,y+1,w-2,h-2,c)};
const E=(x,y,r,c)=>k.disc(x+ox,y+oy,r,c);
const G=(cs,dir,a,stops)=>k.gradient({colors:cs,direction:dir,transition:0,...(stops?{stops}:{}),area:{from:[ox+a[0],oy+a[1]],to:[ox+a[2],oy+a[3]]}});
const her=(x=60)=>{M([[x-44,92],[x-38,72],[x-14,62],[x+14,62],[x+38,72],[x+44,92]],A,K);Q([[x+12,63],[x+34,70],[x+43,85],[x+16,85]],AK);L([[x-26,72],[x-28,85]],K);L([[x+27,72],[x+29,85]],K);
 M([[x-20,40],[x-18,22],[x,12],[x+18,22],[x+20,40],[x+25,58],[x+19,70],[x+8,66],[x,71],[x-9,66],[x-19,70],[x-26,58]],K,P);
 for(const [a,b] of[[-3,-20],[-1,-10],[2,3],[4,12]])L([[x+a,18],[x+b*.9,36],[x+b*1.05,54],[x+b*.9,64]],T);L([[x-14,26],[x-19,42],[x-20,56]],S)};
const row=r=>{oy=r*86;ox=0;k.rect(0,oy,567,oy+85,'transparent',{filled:true})},front=()=>{ox=284};
const cup=(x,y,c)=>{X(x,y,14,13,c);R(x+1,y+1,12,2,K);R(x+10,y+4,3,8,c==P?PT:AK);R(x+14,y+3,4,7,K);R(x+14,y+5,2,3,c)};
const waves=(y0,n,cx,c)=>{for(let i=0;i<n;i++){const y=y0+3+i*4;for(let x=(i*23)%31-20;x<W;x+=46+i*3)R(x+(i%2?F*4:-F*4),y,8+i*2,1,i%3?BP:P);const w=20-((i*7+F*5)%12);R(cx-w/2,y+1,w,2,c)}};
// 7 the sea
row(5);G([BP,PB,P],'down',[0,0,283,41],[14,28]);E(118,30,12,A);R(0,42,W,44,B);R(0,42,W,1,K);waves(43,10,118,A);
const bx=222+F;Q([[bx,42],[bx+26,42],[bx+21,48],[bx+5,48]],K);Q([[bx+12,18],[bx+12,39],[bx+26,39]],P,K);Q([[bx+10,22],[bx+10,39],[bx,39]],A,K);
for(const x of[0,268])for(let y=0;y<86;y+=6){R(x,y,16,5,A);R(x,y+5,16,1,K)}R(16,0,1,H,K);R(267,0,1,H,K);
front();R(96,70,W,5,K);R(96,71,W,3,P);for(let x=98;x<W;x+=14){R(x,75,5,11,K);R(x+1,75,3,11,P)}her();
M([[18,34],[36,25],[84,25],[102,34],[84,42],[36,42]],P,K);M([[40,31],[43,13],[60,7],[77,13],[80,31],[60,36]],P,K);Q([[41,24],[60,29],[79,24],[80,31],[60,36],[40,31]],A,K);Q([[70,10],[77,14],[79,24],[70,27]],PT);for(const x of[26,34,86,93])L([[x,33],[x+3,37]],T);
for(const [x,c] of[[114,A],[132,BP]]){X(x,54,11,16,P);R(x+1,60,9,9,c);R(x+5,48,1,8,K);E(x+9,54,2,'amber')}
// 8 the speech
row(6);R(0,0,W,H,BK);Q([[120,0],[180,0],[250,86],[70,86]],B);
for(let g=0;g<3;g++){const p=[];for(let i=0;i<=8;i++)p.push([g*95+i*12,3+13*Math.sin(i/8*Math.PI)]);k.curve(O(p),P);p.forEach(([x,y],i)=>{if(i%2)Q([[x-5,y+1],[x+5,y+1],[x,y+11]],[A,P,AP,A][(i>>1)%4],K)})}
for(const [n,y0,sx] of[[0,48,84],[1,60,92]])for(let i=0;i<10;i++){const x=sx+i*21+(n*6),j=((i*7+n*3)%5)-2-(F&&(i+n)%3==0?1:0),y=y0+j,h=[K,T,AK,K,P][(i*3+n)%5];M([[x-11,86],[x-9,y+13],[x,y+8],[x+9,y+13],[x+11,86]],[KB,T,B,AK][(i+n)%4],K);E(x,y+2,6,K);E(x,y+2,5,P);M([[x-6,y+3],[x-5,y-4],[x,y-6],[x+5,y-4],[x+6,y+3],[x+3,y-1],[x-3,y-1]],h,K);if((i+n)%3==0){R(x+1,y+2,5,4,P);k.px(x+ox+2,y+oy+6,BP);R(x-3,y+2,2,1,K)}else{R(x-3,y+2,2,1,K);R(x+2,y+2,2,1,K);k.px(x-2+ox,y+4+oy,BP)}}
front();R(0,74,W,12,P);R(0,73,W,1,K);for(let x=0;x<W;x+=16)L([[x,77],[x+8,83],[x+16,77]],PT);her();
M([[44,17],[60,10],[76,17],[88,48],[94,90],[26,90],[32,48]],PB,P);for(const p of[[[50,18],[42,46],[38,85]],[[60,14],[59,46],[60,85]],[[70,18],[79,46],[83,85]]])L(p,P);for(let i=0;i<5;i++)E(46+i*7,15-(i==2?3:i%2?2:0),3,i%2?P:A);
for(const [w,y,c] of[[40,61,P],[28,49,P],[16,37,P]]){X(130-w/2,y,w,13,c);R(130+w/2-5,y+1,4,11,PT);for(let x=130-w/2+2;x<130+w/2-3;x+=5)E(x+1,y+2,1,A)}E(127,32,2,K);R(125,34,5,4,K);E(133,32,2,P);R(131,34,5,4,P);
Q([[104,34],[114,34],[112,50],[106,50]],P,K);Q([[105,40+F],[113,41],[111,48],[107,48]],AP);R(108,50,2,14,P);R(105,63,8,2,P);
// 9 a Tuesday
row(7);R(0,0,W,H,PT);Q([[118,18],[182,18],[216,72],[84,72]],P);X(92,8,40,44,P);R(95,11,34,38,KB);E(119,21,5,P);E(121,20,4,KB);for(const [x,y] of[[99,17],[104,32],[100,41],[122,40]])R(x,y,1,1,P);R(111,11,2,38,P);R(95,29,34,2,P);R(89,51,46,4,P);R(89,55,46,1,K);
R(150,0,1,6,K);Q([[132,18],[168,18],[159,6],[141,6]],A,K);R(140,18,20,2,P);
X(236,8,42,50,P);R(238,24,38,2,K);R(238,42,38,2,K);cup(241,11,A);cup(259,11,B);for(let i=0;i<4;i++)R(241+i*5,29,4,13,[A,P,B,T][i]),R(241+i*5+3,29,1,13,K);X(264,47,9,9,A);L([[268,47],[263,42],[260,43]],K);L([[268,47],[274,41]],K);R(243,50,14,5,T);
R(0,72,W,14,TK);R(0,72,W,1,K);
front();R(0,73,W,13,P);R(0,72,W,1,K);R(0,77,W,2,PT);her();
M([[106,73],[105,62],[116,57],[142,57],[151,62],[150,73],[128,75]],TD,K);M([[109,63],[118,59],[140,59],[146,62],[128,65]],P);for(const x of[117,126,135])L([[x,59],[x+3,66]],K);
R(158,66,20,2,K);X(238,60,22,14,T);R(240,62,7,10,K);R(250,62,7,10,K);R(241,55,5,6,P);R(251,58,5,3,P);if(F)E(256,64,1,A);
// nobody
row(8);G([KB,BK,B],'down',[0,0,283,45],[16,32]);E(206,26,15,P);E(201,22,3,PT);E(211,30,2,PT);E(209,20,1,PT);for(const [x,y] of[[20,8],[58,20],[96,10],[140,16],[164,6],[254,12],[270,30],[36,32]])R(x,y,1,1,P);R(0,46,W,40,BK);R(0,46,W,1,K);waves(47,9,206,P);
front();M([[78,74],[100,65],[142,61],[184,65],[204,74],[142,80]],P,K);M([[110,75],[150,68],[198,72],[160,78]],PT);
for(const x of[124,142])R(x,54,2,13,K);R(122,51,24,4,K);R(123,52,22,1,A);R(143,30,3,22,K);for(const y of[33,39,45])R(139,y,9,3,A);
for(let d=0;d<4;d++)L([[170+d,67],[173+d,48],[169+d,30],[161+d,14]],d==0||d==3?K:TK);
for(const [dx,dy] of[[-30,8],[-22,-6],[-2,-10],[18,-6],[28,8],[-10,16]])Q([[162,14],[162+dx*.5,10+dy*.4],[162+dx+F,14+dy],[162+dx*.5,15+dy*.5]],B,K);E(160,17,2,TK);E(166,17,2,TK)

// 3. run_script on "dreams", frame all: her hair from behind: the same brown waves
const K='outline',P='warm.3',T='plum.2',A='red',TK='warm.0',AK='ink.0';
const C=(p)=>{const n=Math.max(2,Math.floor(62/p.length)),L=p.length,o=[],g=i=>p[(i+L)%L];for(let i=0;i<L;i++)for(let j=0;j<n;j++){const t=j/n,a=g(i-1),b=g(i),c=g(i+1),d=g(i+2);o.push([0,1].map(q=>.5*(2*b[q]+(c[q]-a[q])*t+(2*a[q]-5*b[q]+4*c[q]-d[q])*t*t+(3*b[q]-a[q]-3*c[q]+d[q])*t*t*t)))}return o};
for(const r of[0,1,2,3,4,5,7]){const O=p=>p.map(([x,y])=>[x+344,y+r*86]);
const top=r==5?34:0,cl=q=>O(q.map(([x,y])=>[x,Math.max(top,y)]));
const h=[[-22,70],[-31,63],[-27,52],[-33,41],[-27,24],[-14,12],[0,9],[14,12],[27,24],[33,41],[27,52],[31,63],[22,70],[10,65],[0,71],[-10,65]];
k.polygon(cl(C(h)),T);k.polygon(cl(C([[10,10],[27,24],[33,41],[27,52],[31,63],[22,70],[12,66],[18,50],[20,30]])),TK);k.polygon(cl(C(h)),K,{filled:false});
for(const p of[[[-3,14],[-18,30],[-22,42],[-17,54],[-22,66]],[[0,14],[-9,32],[-13,46],[-8,56],[-12,64]],[[3,14],[9,32],[5,46],[10,58],[5,66]],[[7,14],[20,30],[23,42],[18,54],[24,66]]])k.curve(cl(p),K);
k.curve(cl([[-8,15],[-21,28],[-25,40]]),P);k.curve(cl([[-23,54],[-26,62]]),P);
if(r==5){const M=(p,c)=>{const q=O(C(p));k.polygon(q,c);k.polygon(q,K,{filled:false})};M([[-42,34],[-24,25],[24,25],[42,34],[24,42],[-24,42]],P);M([[-20,31],[-17,13],[0,7],[17,13],[20,31],[0,36]],P);const b=O([[-19,24],[0,29],[19,24],[20,31],[0,36],[-20,31]]);k.polygon(b,A);k.polygon(b,K,{filled:false});for(const x of[-34,-26,26,33])k.curve(O([[x,33],[x+3,37]]),T)}}

// 4. run_script on "dreams", frame all: wiping two spills
k.rect(284,344,295,414,'transparent',{filled:true});k.rect(284,516,296,588,'transparent',{filled:true});

