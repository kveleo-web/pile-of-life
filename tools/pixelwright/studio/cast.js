// 1. run_script on "cast", frame 0: Hendrik and Mara: planes of the face, one light from the left
const K='outline',P='warm.3',T='plum.2',A='red',B='screen.2',S='plum.3',PT='plum.6',PD='plum.4',TK='warm.0',TD='plum.5',AK='ink.0',AP='pink',BK='screen.1',KB='mood.0',BP='screen.3';
let ox=0,oy=0;
const C=(p,cl=1)=>{const n=Math.max(2,Math.floor(62/p.length)),L=p.length,o=[],g=i=>cl?p[(i+L)%L]:p[Math.max(0,Math.min(L-1,i))];for(let i=0;i<(cl?L:L-1);i++)for(let j=0;j<n;j++){const t=j/n,a=g(i-1),b=g(i),c=g(i+1),d=g(i+2);o.push([0,1].map(q=>.5*(2*b[q]+(c[q]-a[q])*t+(2*a[q]-5*b[q]+4*c[q]-d[q])*t*t+(3*b[q]-a[q]-3*c[q]+d[q])*t*t*t)))}if(!cl)o.push(p[L-1]);return o};
const O=q=>q.map(([x,y])=>[Math.max(ox,Math.min(ox+87,x+ox)),Math.min(oy+99,y+oy)]);
const M=(p,c,l)=>{const q=O(C(p));if(c)k.polygon(q,c);if(l)k.polygon(q,l,{filled:false})};
const Q=(p,c,l)=>{const q=O(p);if(c)k.polygon(q,c);if(l)k.polygon(q,l,{filled:false})};
const L=(p,c)=>k.curve(O(p),c);
const on=(p,c,only)=>{const q=C(p);let d=1e9,e=-1e9;q.forEach(([x,y])=>{d=Math.min(d,y);e=Math.max(e,y)});for(let y=Math.max(0,Math.floor(d));y<=Math.min(99,e);y++){const h=[];for(let i=0,j=q.length-1;i<q.length;j=i++){const [a,b]=q[i],[u,v]=q[j];if((b>y)!=(v>y))h.push((u-a)*(y-b)/(v-b)+a)}h.sort((a,b)=>a-b);for(let i=0;i+1<h.length;i+=2){let s=-1;for(let x=Math.max(0,Math.ceil(h[i]));x<=Math.min(87,h[i+1])+1;x++){const ok=x<=Math.min(87,h[i+1])&&only.includes(k.get(x+ox,y+oy));if(ok&&s<0)s=x;if(!ok&&s>=0){k.line(s+ox,y+oy,x-1+ox,y+oy,c);s=-1}}}}};
const lk=(p,w,c,l)=>{const q=C(p,0),n=q.length-1,a=[],b=[];q.forEach(([x,y],i)=>{if(i%2&&i<n)return;const u=q[Math.max(0,i-1)],v=q[Math.min(n,i+1)],d=Math.hypot(v[0]-u[0],v[1]-u[1])||1,r=w/2*Math.sin(Math.PI*Math.min(1,.12+.88*i/n));a.push([x-(v[1]-u[1])/d*r,y+(v[0]-u[0])/d*r]);b.push([x+(v[1]-u[1])/d*r,y-(v[0]-u[0])/d*r])});Q(a.concat(b.reverse()).slice(0,64),c,l)};
const E=(x,y,r,c)=>k.disc(x+ox,y+oy,r,c),R=(x,y,w,h,c)=>k.rect(x+ox,y+oy,x+ox+w-1,y+oy+h-1,c,{filled:true});
const st=(x,y,r,m)=>r.forEach((s,j)=>[...s].forEach((c,i)=>{if(m[c])k.px(x+i+ox,y+j+oy,m[c])}));
const X=44;
const eyes={n:["..KKKKKK...",".KKKKKKKKK.","KPPKWKPPPK.",".DPKKKPPK..","...DDDDD..."],w:["..KKKKKK...",".KKKKKKKKK.","KPPKWKPPPK.",".KKKKKKKK.."],t:["..KKKKKK...",".KDDDDDDKK.","KPPPKKPPPK.","KPPPKKPPPK.",".DPPPPPPK..","...KKKKK..."]};
function person(col,o){ox=col*88;oy=0;k.rect(ox,0,ox+87,299,'transparent',{filled:true});
const dk=o.dark,b=dk?T:P,l=dk?PT:P,m=dk?T:PT,d=dk?TK:T,sk=[b,l,m,d],hw=o.hw||18,j=o.jaw||10,ch=o.chin||71,nw=o.nw||8;
if(o.back)o.back();
Q([[X-nw,60],[X+nw,60],[X+nw+1,80],[X+nw+12,88],[X,99],[X-nw-12,88],[X-nw-1,80]],b,K);
o.wear(b,d);
if(o.ears!==0)for(const s of[-1,1]){M([[X+s*(hw-1),41],[X+s*(hw+4),40],[X+s*(hw+4),48],[X+s*(hw+1),55],[X+s*(hw-1),53]],s<0?b:d,K);L([[X+s*(hw+1),44],[X+s*(hw+2),48],[X+s*hw,51]],K)}
on([[X-nw,66],[X+nw+1,62],[X+nw+2,86],[X+3,82],[X-nw,74]],K,sk);
const F=[[X-hw,32],[X-hw+4,19],[X,14],[X+hw-4,19],[X+hw,32],[X+hw-.5,47],[X+hw-3,58],[X+j,ch-5],[X+4,ch],[X-4,ch],[X-j,ch-5],[X-hw+3,58],[X-hw+.5,47]];M(F,b,K);
if(dk)on([[X-hw,28],[X-6,18],[X+2,24],[X-2,36],[X-4,50],[X-10,62],[X-hw+2,56]],l,[b]);
on([[X+hw,22],[X+hw-7,34],[X+hw-6,46],[X+hw-9,56],[X+7,ch-6],[X+3,ch+3],[X+24,ch+3],[X+24,30]],m===b?d:m,sk);
on([[X+hw+1,28],[X+hw-4,38],[X+hw-3,50],[X+hw-7,60],[X+j-2,ch-4],[X+6,ch+3],[X+26,ch+3],[X+26,30]],d,sk);
on([[X-hw+2,55],[X-hw+8,57],[X-j+2,64],[X-j,ch-3],[X-hw-1,60]],dk?b:m,sk);
for(const s of[-1,1])on([[X+s*4,40],[X+s*10,37],[X+s*17,40],[X+s*17,46],[X+s*10,44],[X+s*5,46]],s<0?m:d,sk);
on([[X+1,40],[X+4,44],[X+4,50],[X+7,55],[X+2,58],[X,52]],d,sk);L([[X+3,43],[X+3,49],[X+6,54],[X+5,57]],K);st(X-5,55,["KK........","K........K",".KK.KK.KK."],{K});
if(o.lines)for(const s of[-1,1]){L([[X+s*7,55],[X+s*10,60],[X+s*10,64]],s<0?S:K);L([[X+s*6,51],[X+s*11,52],[X+s*15,50]],S)}
if(o.beard){const p=[[X-hw+.5,47],[X-hw+4,54],[X-8,57],[X-6,55.5],[X+6,55.5],[X+8,57],[X+hw-4,54],[X+hw-.5,47],[X+hw-2,60],[X+j,ch-3],[X+4,ch+1],[X-4,ch+1],[X-j,ch-3],[X-hw+2,60]];on(p,o.beard[0],sk);on(p.map(([x,y])=>[x*.5+30,y+2]),o.beard[1],[o.beard[0]])}
if(o.front)o.front(sk);
k.copy({area:{from:[ox,0],to:[ox+87,99]},to:[ox,100]});k.copy({area:{from:[ox,0],to:[ox+87,99]},to:[ox,200]});
for(let q=0;q<3;q++){oy=q*100;const e=eyes['nwt'[q]],by=44-(o.by||7);
for(const s of[-1,1]){e.forEach((r,y)=>[...r].forEach((c,i)=>{if(c!='.')k.px(ox+(s<0?28+i:59-i),oy+42-(q==2?1:0)+y,c=='K'?K:c=='D'?d:P)}));
if(o.lash){k.px(ox+X+s*17,oy+42,K);k.px(ox+X+s*18,oy+41,K);k.px(ox+X+s*17,oy+44,K)}
const w=o.brow||2.6,c=o.bc||K,pt=[[X+s*4,by+(q==2?3:1)],[X+s*10,by-(q==2?0:q==1?3:2)],[X+s*17,by+(q==2?0:2)]];lk(pt,w,c);L(pt,c);if(!o.lash)L([[X+s*8,50],[X+s*13,49]],S)}
const y=62,lp=o.lip;
if(q==1){st(X-10,y-2,["K..................K",".KKKKKKKKKKKKKKKKKK.","..KPPPPPPPPPPPPPPK..","...KPPPPPPPPPPPPK...","....LLLLLLLLLLLL....","......LLLLLLLL......"],{K,P,L:lp||K})}
else if(q==2){if(lp)st(X-6,y-1,[".AAAAAAAAAAA","KKKKKKKKKKKK","AAAAAAAAAAA."],{K,A:lp});else L([[X-7,y+1],[X,y],[X+7,y+1]],K);st(X-9,y,["K................K"],{K})}
else if(lp)st(X-7,y-2,["...AAA.AAA....",".AAAAAAAAAADD.","KKKKKKKKKKKKKK","..AAAAAAAADD..","....APPAAD...."],{K,P,A:lp,D:AK});else{L([[X-8,y],[X-2,y+1],[X+7,y]],K);R(X-3,y+3,7,1,K)}
if(o.extra)o.extra(q)}oy=0}
const sh=(c,dc,y=84)=>{Q([[4,99],[6,y+9],[18,y+2],[33,y-3],[55,y-3],[70,y+2],[82,y+9],[84,99]],c,K);on([[60,y-4],[88,y],[88,99],[56,99],[66,y+8]],dc,[c])};
const v=(b,w,d)=>{Q([[X-w,78],[X+w,78],[X,d]],b);L([[X-w,79],[X,d]],K);L([[X+w,79],[X,d]],K)};
person(0,{hw:19,jaw:13,chin:73,nw:10,lines:1,brow:3.4,bc:S,beard:[PD,T],wear:(b)=>{sh(P,PT);Q([[30,80],[58,80],[X,99]],P,K);v(b,8,91);Q([[4,99],[6,93],[20,85],[30,81],[38,99]],B,K);Q([[84,99],[82,93],[68,85],[58,81],[50,99]],BK,K);L([[30,82],[37,99]],P);L([[58,82],[51,99]],P);for(const y of[89,95]){k.line(9,y+2,33,y,K);k.line(55,y,79,y+2,K)}R(16,91,7,3,A)},
front:()=>{M([[24,44],[22,30],[26,16],[38,6],[53,5],[64,13],[67,28],[64,44],[61,32],[57,23],[46,19],[34,24],[28,33]],T,K);on([[46,4],[70,8],[68,44],[62,40],[60,24],[50,16]],TK,[T]);lk([[29,27],[33,15],[50,8]],6,PT,K);lk([[33,24],[42,14],[60,13]],6,P,K);lk([[38,22],[50,16],[63,24]],4,PT,K);R(23,34,4,8,PT);R(62,34,4,8,TK)}});
const curl=(x,y,r,c,hi)=>{E(x,y,r,c);L([[x-r+2,y+1],[x-r+3,y-r+3],[x+1,y-r+2],[x+r-3,y-1]],hi)};
person(1,{hw:17.5,jaw:8,nw:6,lash:1,lip:A,brow:1.8,ears:0,back:()=>{for(let i=0;i<19;i++){const a=2.45+4.5*i/18;E(44+27*Math.cos(a),40+30*Math.sin(a),9,K)}Q([[17,44],[71,44],[75,76],[13,76]],K);for(const[x,y]of[[13,42],[12,56],[14,69],[20,79],[18,28],[26,16],[75,42],[76,56],[74,69],[68,79],[70,28],[62,16]])curl(x,y,8,K,x<44?A:AK)},
wear:(b,d)=>{sh(PT,TD);v(b,11,99);lk([[31,79],[35,90],[44,103]],7,P,K);lk([[57,79],[53,90],[44,103]],7,PT,K);for(let i=0;i<6;i++)k.px(35+i*2+0,88+i*2,S);L([[37,84],[44,91],[51,84]],K);E(44,92,2,A);for(let i=0;i<5;i++){L([[8+i*5,99],[12+i*4,90]],S);L([[80-i*5,99],[76-i*4,90]],K)}},
front:()=>{for(const[x,y,r]of[[27,27,7],[33,18,8],[43,14,8],[53,16,8],[61,25,7],[25,37,5],[63,36,5]])curl(x,y,r,K,x<44?A:x<54?AP:AK);for(const[x,y]of[[-13,54],[-10,56],[-14,57],[9,56],[12,54],[-7,53],[13,57]])R(X+x,y,1,1,S)},
extra:()=>{for(const s of[-1,1]){k.ellipse(ox+X+s*21-4,oy+58,ox+X+s*21+4,oy+68,P);k.ellipse(ox+X+s*21-3,oy+59,ox+X+s*21+3,oy+67,K)}}});

// 2. run_script on "cast", frame 0: Jonas, Dana, Teo and Ruth
const K='outline',P='warm.3',T='plum.2',A='red',B='screen.2',S='plum.3',PT='plum.6',PD='plum.4',TK='warm.0',TD='plum.5',AK='ink.0',AP='pink',BK='screen.1',KB='mood.0',BP='screen.3';
let ox=0,oy=0;
const C=(p,cl=1)=>{const n=Math.max(2,Math.floor(62/p.length)),L=p.length,o=[],g=i=>cl?p[(i+L)%L]:p[Math.max(0,Math.min(L-1,i))];for(let i=0;i<(cl?L:L-1);i++)for(let j=0;j<n;j++){const t=j/n,a=g(i-1),b=g(i),c=g(i+1),d=g(i+2);o.push([0,1].map(q=>.5*(2*b[q]+(c[q]-a[q])*t+(2*a[q]-5*b[q]+4*c[q]-d[q])*t*t+(3*b[q]-a[q]-3*c[q]+d[q])*t*t*t)))}if(!cl)o.push(p[L-1]);return o};
const O=q=>q.map(([x,y])=>[Math.max(ox,Math.min(ox+87,x+ox)),Math.min(oy+99,y+oy)]);
const M=(p,c,l)=>{const q=O(C(p));if(c)k.polygon(q,c);if(l)k.polygon(q,l,{filled:false})};
const Q=(p,c,l)=>{const q=O(p);if(c)k.polygon(q,c);if(l)k.polygon(q,l,{filled:false})};
const L=(p,c)=>k.curve(O(p),c);
const on=(p,c,only)=>{const q=C(p);let d=1e9,e=-1e9;q.forEach(([x,y])=>{d=Math.min(d,y);e=Math.max(e,y)});for(let y=Math.max(0,Math.floor(d));y<=Math.min(99,e);y++){const h=[];for(let i=0,j=q.length-1;i<q.length;j=i++){const [a,b]=q[i],[u,v]=q[j];if((b>y)!=(v>y))h.push((u-a)*(y-b)/(v-b)+a)}h.sort((a,b)=>a-b);for(let i=0;i+1<h.length;i+=2){let s=-1;for(let x=Math.max(0,Math.ceil(h[i]));x<=Math.min(87,h[i+1])+1;x++){const ok=x<=Math.min(87,h[i+1])&&only.includes(k.get(x+ox,y+oy));if(ok&&s<0)s=x;if(!ok&&s>=0){k.line(s+ox,y+oy,x-1+ox,y+oy,c);s=-1}}}}};
const lk=(p,w,c,l)=>{const q=C(p,0),n=q.length-1,a=[],b=[];q.forEach(([x,y],i)=>{if(i%2&&i<n)return;const u=q[Math.max(0,i-1)],v=q[Math.min(n,i+1)],d=Math.hypot(v[0]-u[0],v[1]-u[1])||1,r=w/2*Math.sin(Math.PI*Math.min(1,.12+.88*i/n));a.push([x-(v[1]-u[1])/d*r,y+(v[0]-u[0])/d*r]);b.push([x+(v[1]-u[1])/d*r,y-(v[0]-u[0])/d*r])});Q(a.concat(b.reverse()).slice(0,64),c,l)};
const E=(x,y,r,c)=>k.disc(x+ox,y+oy,r,c),R=(x,y,w,h,c)=>k.rect(x+ox,y+oy,x+ox+w-1,y+oy+h-1,c,{filled:true});
const st=(x,y,r,m)=>r.forEach((s,j)=>[...s].forEach((c,i)=>{if(m[c])k.px(x+i+ox,y+j+oy,m[c])}));
const X=44;
const eyes={n:["..KKKKKK...",".KKKKKKKKK.","KPPKWKPPPK.","KPPKKKPPPK.",".DPPKPPPK..","...DDDDD..."],w:["..KKKKKK...",".KKKKKKKKK.","KPPKWKPPPK.",".PPKKKPPP..",".KKKKKKKK.."],t:["..KKKKKK...",".KDDDDDDKK.","KPPPKKPPPK.","KPPPKKPPPK.",".DPPPPPPK..","...KKKKK..."]};
const eye=(q,d)=>{for(const s of[-1,1])eyes['nwt'[q]].forEach((r,y)=>[...r].forEach((c,i)=>{if(c!='.')k.px(ox+(s<0?28+i:59-i),oy+42-(q==2?1:0)+y,c=='K'?K:c=='D'?d:P)}))};
for(let c=0;c<2;c++)for(let q=0;q<2;q++){ox=c*88;oy=q*100;eye(q,T)}oy=0;
function person(col,o){ox=col*88;oy=0;k.rect(ox,0,ox+87,299,'transparent',{filled:true});
const dk=o.dark,b=dk?T:P,l=dk?PT:P,m=dk?T:PT,d=dk?TK:T,sk=[b,l,m,d],hw=o.hw||18,j=o.jaw||10,ch=o.chin||71,nw=o.nw||8;
if(o.back)o.back();
Q([[X-nw,60],[X+nw,60],[X+nw+1,80],[X+nw+12,88],[X,99],[X-nw-12,88],[X-nw-1,80]],b,K);
o.wear(b,d);
if(o.ears!==0)for(const s of[-1,1]){M([[X+s*(hw-1),41],[X+s*(hw+4),40],[X+s*(hw+4),48],[X+s*(hw+1),55],[X+s*(hw-1),53]],s<0?b:d,K);L([[X+s*(hw+1),44],[X+s*(hw+2),48],[X+s*hw,51]],K)}
on([[X-nw,66],[X+nw+1,62],[X+nw+2,86],[X+3,82],[X-nw,74]],K,sk);
const F=[[X-hw,32],[X-hw+4,19],[X,14],[X+hw-4,19],[X+hw,32],[X+hw-.5,47],[X+hw-3,58],[X+j,ch-5],[X+4,ch],[X-4,ch],[X-j,ch-5],[X-hw+3,58],[X-hw+.5,47]];M(F,b,K);
if(dk)on([[X-hw,28],[X-6,18],[X+2,24],[X-2,36],[X-4,50],[X-10,62],[X-hw+2,56]],l,[b]);
on([[X+hw,22],[X+hw-7,34],[X+hw-6,46],[X+hw-9,56],[X+7,ch-6],[X+3,ch+3],[X+24,ch+3],[X+24,30]],m===b?d:m,sk);
on([[X+hw+1,28],[X+hw-4,38],[X+hw-3,50],[X+hw-7,60],[X+j-2,ch-4],[X+6,ch+3],[X+26,ch+3],[X+26,30]],d,sk);
on([[X-hw+2,55],[X-hw+8,57],[X-j+2,64],[X-j,ch-3],[X-hw-1,60]],dk?b:m,sk);
for(const s of[-1,1])on([[X+s*4,40],[X+s*10,37],[X+s*17,40],[X+s*17,46],[X+s*10,44],[X+s*5,46]],s<0?m:d,sk);
on([[X+1,40],[X+4,44],[X+4,50],[X+7,55],[X+2,58],[X,52]],d,sk);L([[X+3,43],[X+3,49],[X+6,54],[X+5,57]],K);st(X-5,55,["KK........","K........K",".KK.KK.KK."],{K});
if(o.lines)for(const s of[-1,1]){L([[X+s*7,55],[X+s*10,60],[X+s*10,64]],s<0&&!dk?S:K);L([[X+s*8,51],[X+s*14,51]],dk?K:S)}
if(o.beard){const p=[[X-hw+.5,47],[X-hw+4,54],[X-8,57],[X-6,55.5],[X+6,55.5],[X+8,57],[X+hw-4,54],[X+hw-.5,47],[X+hw-2,60],[X+j,ch-3],[X+4,ch+1],[X-4,ch+1],[X-j,ch-3],[X-hw+2,60]];on(p,o.beard[0],sk);on(p.map(([x,y])=>[x*.45+22,y+1]),o.beard[1],[o.beard[0]])}
if(o.front)o.front(sk);
k.copy({area:{from:[ox,0],to:[ox+87,99]},to:[ox,100]});k.copy({area:{from:[ox,0],to:[ox+87,99]},to:[ox,200]});
for(let q=0;q<3;q++){oy=q*100;const by=44-(o.by||7);eye(q,d);
for(const s of[-1,1]){if(o.lash){k.px(ox+X+s*17,oy+42,K);k.px(ox+X+s*18,oy+41,K);k.px(ox+X+s*17,oy+44,K)}
const w=o.brow||2.6,c=o.bc||K,pt=[[X+s*4,by+(q==2?3:1)],[X+s*10,by-(q==2?0:q==1?3:2)],[X+s*17,by+(q==2?0:2)]];lk(pt,w,c);L(pt,c)}
const y=62,lp=o.lip;
if(q==1)st(X-10,y-2,["K..................K",".KKKKKKKKKKKKKKKKKK.","..KPPPPPPPPPPPPPPK..","...KPPPPPPPPPPPPK...","....LLLLLLLLLLLL....","......LLLLLLLL......"],{K,P,L:lp||K});
else if(q==2){if(lp)st(X-6,y-1,[".AAAAAAAAAAA","KKKKKKKKKKKK","AAAAAAAAAAA."],{K,A:lp});else if(o.beard)R(X-6,y,12,2,P);else L([[X-7,y+1],[X,y],[X+7,y+1]],K);if(!o.beard)st(X-9,y,["K................K"],{K})}
else if(lp)st(X-7,y-2,["...AAA.AAA....",".AAAAAAAAAADD.","KKKKKKKKKKKKKK","..AAAAAAAADD..","....APPAAD...."],{K,P,A:lp,D:AK});else if(o.beard)st(X-6,y,["PPPPPPPPPPPP","..PPPPPPPP.."],{P});else{L([[X-8,y],[X-2,y+1],[X+7,y]],K);R(X-3,y+3,7,1,K)}
if(o.extra)o.extra(q)}oy=0}
const sh=(c,dc,y=84)=>{Q([[4,99],[6,y+9],[18,y+2],[33,y-3],[55,y-3],[70,y+2],[82,y+9],[84,99]],c,K);on([[60,y-4],[88,y],[88,99],[56,99],[66,y+8]],dc,[c])};
const v=(b,w,d)=>{Q([[X-w,78],[X+w,78],[X,d]],b);L([[X-w,79],[X,d]],K);L([[X+w,79],[X,d]],K)};
const curl=(x,y,r,c,hi)=>{E(x,y,r,c);L([[x-r+2,y+1],[x-r+3,y-r+3],[x+1,y-r+2],[x+r-3,y-1]],hi)};
const specs=(c,w,h,y)=>{for(const s of[-1,1]){const x=X+s*10.5,p=[[x-w,y],[x+w,y],[x+w,y+h-3],[x+w-3,y+h],[x-w+3,y+h],[x-w,y+h-3]];Q(p,null,c);k.line(ox+x-w,oy+y+1,ox+x+w,oy+y+1,c);k.line(ox+x+s*w,oy+y+2,ox+X+s*19,oy+y+3,c)}k.line(ox+X-2,oy+y+2,ox+X+2,oy+y+2,c)};
person(2,{hw:18,jaw:12,nw:10,brow:3.6,by:6,beard:[K,TK],wear:(b,d)=>{sh(K,K);M([[20,88],[28,76],[44,86],[60,76],[68,88],[54,98],[34,98]],TK,K);v(b,7,90);L([[14,99],[18,90]],T);L([[24,99],[26,95]],T);R(37,92,2,8,P);R(50,92,2,8,P);for(const s of[-1,1]){M([[X+s*13,75],[X+s*23,72],[X+s*26,82],[X+s*22,91],[X+s*14,90]],s<0?T:TK,K);M([[X+s*16,78],[X+s*21,77],[X+s*22,84],[X+s*18,87]],A,K)}L([[21,74],[30,84],[36,86]],K)},
front:()=>{M([[25,43],[21,31],[24,18],[20,12],[31,11],[33,4],[42,8],[52,3],[54,8],[64,8],[62,14],[69,22],[65,30],[63,43],[60,30],[55,34],[52,24],[46,33],[41,24],[35,34],[32,26],[28,32]],K);lk([[25,30],[28,18],[36,11]],5,TK);lk([[34,29],[38,17],[48,9]],5,TK);lk([[47,28],[50,18],[60,13]],4,TK);L([[26,25],[29,17],[34,13]],T);L([[36,22],[40,14],[46,10]],T)}});
person(3,{dark:1,hw:17.5,jaw:9,nw:7,lash:1,lip:A,brow:2.4,wear:(b,d)=>{sh(P,PT);Q([[31,80],[57,80],[X,99]],K);v(b,8,90);for(const s of[-1,1])Q([[X+s*11,79],[X+s*21,86],[X+s*15,90],[X+s*18,93],[X,99]],s<0?P:PT,K);k.line(ox+10,99,ox+13,93,K);R(19,94,6,4,A);for(let i=0;i<5;i++)E(X-6+i*3,84+2*(1-Math.abs(i-2)/2)+2,1,A)},
front:()=>{M([[26,42],[24,28],[29,13],[44,7],[59,13],[64,28],[62,42],[60,29],[54,22],[44,20],[34,22],[28,29]],K);on([[26,28],[31,14],[44,9],[50,13],[36,20],[29,30]],KB,[K]);L([[30,20],[36,13],[45,11]],T)},
extra:()=>{for(const s of[-1,1]){E(X+s*21,57,3,s<0?A:AK);E(X+s*21,64,2,P)}}});
person(4,{hw:17.5,jaw:9.5,nw:7,brow:2.8,by:8,wear:(b,d)=>{sh(B,BK);for(let x=10;x<84;x+=9)k.line(ox+x,99,ox+x+(44-x)*.12,86,x<60?BK:K);for(const y of[89,95])k.line(ox+8,y,ox+80,y,K);v(b,8,91);for(const s of[-1,1])Q([[X+s*8,77],[X+s*17,86],[X+s*10,94],[X,89]],s<0?B:BK,K);k.line(ox+X,90,ox+X,99,K);L([[34,84],[38,99]],A);L([[54,84],[50,99]],A)},
front:()=>{for(const[x,y,r]of[[26,33,6],[25,24,7],[29,15,7],[37,10,7],[47,9,8],[57,14,7],[63,23,7],[63,33,5],[35,21,5],[44,20,5],[53,21,5]])curl(x,y,r,K,x<40?T:x<52?PD:TK)},
extra:(q)=>{specs(K,8,11,40);if(q==2)for(const s of[-1,1])k.line(ox+X+s*10-5,oy+48,ox+X+s*10+2,oy+41,P)}});
person(5,{dark:1,hw:18,jaw:10.5,nw:7,lash:1,lip:A,brow:2,by:9,lines:1,back:()=>{M([[29,18],[25,7],[35,1],[53,1],[63,7],[59,18]],TK,K);for(let x=30;x<62;x+=5)L([[x,2],[x+(44-x)*.15,10],[x+(44-x)*.3,17]],K)},
wear:(b,d)=>{sh(AK,K);Q([[30,80],[58,80],[X,98]],P,K);v(b,7,89);on([[14,84],[30,82],[30,99],[8,99]],A,[AK]);L([[26,99],[30,90]],K);L([[15,99],[18,92]],K)},
front:()=>{M([[26,42],[24,29],[29,17],[44,12],[59,17],[64,29],[62,42],[59,29],[44,22],[29,29]],TK,K);on([[24,34],[30,17],[42,13],[40,22],[28,31]],T,[TK]);for(let x=28;x<63;x+=5)L([[x,29-6*(1-Math.abs(x-45)/18)],[44+(x-44)*.75,17]],K);for(let i=0;i<4;i++)L([[29,17+i],[44,12+i],[59,17+i]],i==3?K:i==0?AP:A)},
extra:()=>{specs(K,7,7,44);for(const s of[-1,1])for(let i=0;i<13;i++)k.px(ox+X+s*(21-(i%2)),oy+48+i*3,i%2?K:P)}});

// 3. run_script on "cast", frame 0: Felix, Lotte, Sabine and Annelies
const K='outline',P='warm.3',T='plum.2',A='red',B='screen.2',S='plum.3',PT='plum.6',PD='plum.4',TK='warm.0',TD='plum.5',AK='ink.0',AP='pink',BK='screen.1',KB='mood.0',BP='screen.3';
let ox=0,oy=0;
const C=(p,cl=1)=>{const n=Math.max(2,Math.floor(62/p.length)),L=p.length,o=[],g=i=>cl?p[(i+L)%L]:p[Math.max(0,Math.min(L-1,i))];for(let i=0;i<(cl?L:L-1);i++)for(let j=0;j<n;j++){const t=j/n,a=g(i-1),b=g(i),c=g(i+1),d=g(i+2);o.push([0,1].map(q=>.5*(2*b[q]+(c[q]-a[q])*t+(2*a[q]-5*b[q]+4*c[q]-d[q])*t*t+(3*b[q]-a[q]-3*c[q]+d[q])*t*t*t)))}if(!cl)o.push(p[L-1]);return o};
const O=q=>q.map(([x,y])=>[Math.max(ox,Math.min(ox+87,x+ox)),Math.min(oy+99,y+oy)]);
const M=(p,c,l)=>{const q=O(C(p));if(c)k.polygon(q,c);if(l)k.polygon(q,l,{filled:false})};
const Q=(p,c,l)=>{const q=O(p);if(c)k.polygon(q,c);if(l)k.polygon(q,l,{filled:false})};
const L=(p,c)=>k.curve(O(p),c);
const on=(p,c,only)=>{const q=C(p);let d=1e9,e=-1e9;q.forEach(([x,y])=>{d=Math.min(d,y);e=Math.max(e,y)});for(let y=Math.max(0,Math.floor(d));y<=Math.min(99,e);y++){const h=[];for(let i=0,j=q.length-1;i<q.length;j=i++){const [a,b]=q[i],[u,v]=q[j];if((b>y)!=(v>y))h.push((u-a)*(y-b)/(v-b)+a)}h.sort((a,b)=>a-b);for(let i=0;i+1<h.length;i+=2){let s=-1;for(let x=Math.max(0,Math.ceil(h[i]));x<=Math.min(87,h[i+1])+1;x++){const ok=x<=Math.min(87,h[i+1])&&only.includes(k.get(x+ox,y+oy));if(ok&&s<0)s=x;if(!ok&&s>=0){k.line(s+ox,y+oy,x-1+ox,y+oy,c);s=-1}}}}};
const lk=(p,w,c,l)=>{const q=C(p,0),n=q.length-1,a=[],b=[];q.forEach(([x,y],i)=>{if(i%2&&i<n)return;const u=q[Math.max(0,i-1)],v=q[Math.min(n,i+1)],d=Math.hypot(v[0]-u[0],v[1]-u[1])||1,r=w/2*Math.sin(Math.PI*Math.min(1,.12+.88*i/n));a.push([x-(v[1]-u[1])/d*r,y+(v[0]-u[0])/d*r]);b.push([x+(v[1]-u[1])/d*r,y-(v[0]-u[0])/d*r])});Q(a.concat(b.reverse()).slice(0,64),c,l)};
const E=(x,y,r,c)=>k.disc(x+ox,y+oy,r,c),R=(x,y,w,h,c)=>k.rect(x+ox,y+oy,x+ox+w-1,y+oy+h-1,c,{filled:true});
const st=(x,y,r,m)=>r.forEach((s,j)=>[...s].forEach((c,i)=>{if(m[c])k.px(x+i+ox,y+j+oy,m[c])}));
const X=44;
const eyes={n:["..KKKKKK...",".KKKKKKKKK.","KPPKWKPPPK.","KPPKKKPPPK.",".DPPKPPPK..","...DDDDD..."],w:["..KKKKKK...",".KKKKKKKKK.","KPPKWKPPPK.",".PPKKKPPP..",".KKKKKKKK.."],t:["..KKKKKK...",".KDDDDDDKK.","KPPPKKPPPK.","KPPPKKPPPK.",".DPPPPPPK..","...KKKKK..."]};
const eye=(q,d)=>{for(const s of[-1,1])eyes['nwt'[q]].forEach((r,y)=>[...r].forEach((c,i)=>{if(c!='.')k.px(ox+(s<0?28+i:59-i),oy+42-(q==2?1:0)+y,c=='K'?K:c=='D'?d:P)}))};
function person(col,o){ox=col*88;oy=0;k.rect(ox,0,ox+87,299,'transparent',{filled:true});
const b=P,m=PT,d=T,sk=[b,m,d],hw=o.hw||18,j=o.jaw||10,ch=o.chin||71,nw=o.nw||8;
if(o.back)o.back();
Q([[X-nw,60],[X+nw,60],[X+nw+1,80],[X+nw+12,88],[X,99],[X-nw-12,88],[X-nw-1,80]],b,K);
o.wear(b,d);
if(o.ears!==0)for(const s of[-1,1]){M([[X+s*(hw-1),41],[X+s*(hw+4),40],[X+s*(hw+4),48],[X+s*(hw+1),55],[X+s*(hw-1),53]],s<0?b:d,K);L([[X+s*(hw+1),44],[X+s*(hw+2),48],[X+s*hw,51]],K)}
on([[X-nw,66],[X+nw+1,62],[X+nw+2,86],[X+3,82],[X-nw,74]],K,sk);
const F=[[X-hw,32],[X-hw+4,19],[X,14],[X+hw-4,19],[X+hw,32],[X+hw-.5,47],[X+hw-3,58],[X+j,ch-5],[X+4,ch],[X-4,ch],[X-j,ch-5],[X-hw+3,58],[X-hw+.5,47]];M(F,b,K);
on([[X+hw,22],[X+hw-7,34],[X+hw-6,46],[X+hw-9,56],[X+7,ch-6],[X+3,ch+3],[X+24,ch+3],[X+24,30]],m,sk);
on([[X+hw+1,28],[X+hw-4,38],[X+hw-3,50],[X+hw-7,60],[X+j-2,ch-4],[X+6,ch+3],[X+26,ch+3],[X+26,30]],d,sk);
on([[X-hw+2,55],[X-hw+8,57],[X-j+2,64],[X-j,ch-3],[X-hw-1,60]],m,sk);
for(const s of[-1,1])on([[X+s*4,40],[X+s*10,37],[X+s*17,40],[X+s*17,46],[X+s*10,44],[X+s*5,46]],s<0?m:d,sk);
on([[X+1,40],[X+4,44],[X+4,50],[X+7,55],[X+2,58],[X,52]],d,sk);L([[X+3,43],[X+3,49],[X+6,54],[X+5,57]],K);st(X-5,55,["KK........","K........K",".KK.KK.KK."],{K});
if(o.lines)for(const s of[-1,1]){L([[X+s*7,55],[X+s*10,60],[X+s*10,64]],s<0?S:K);L([[X+s*8,51],[X+s*14,51]],S)}
if(o.front)o.front(sk);
k.copy({area:{from:[ox,0],to:[ox+87,99]},to:[ox,100]});k.copy({area:{from:[ox,0],to:[ox+87,99]},to:[ox,200]});
for(let q=0;q<3;q++){oy=q*100;const by=44-(o.by||7);eye(q,d);
for(const s of[-1,1]){if(o.lash){k.px(ox+X+s*17,oy+42,K);k.px(ox+X+s*18,oy+41,K);k.px(ox+X+s*17,oy+44,K)}
const w=o.brow||2.6,c=o.bc||K,pt=[[X+s*4,by+(q==2?3:1)],[X+s*10,by-(q==2?0:q==1?3:2)],[X+s*17,by+(q==2?0:2)]];if(!o.nobrow){lk(pt,w,c);L(pt,c)}}
const y=62,lp=o.lip;
if(q==1)st(X-10,y-2,["K..................K",".KKKKKKKKKKKKKKKKKK.","..KPPPPPPPPPPPPPPK..","...KPPPPPPPPPPPPK...","....LLLLLLLLLLLL....","......LLLLLLLL......"],{K,P,L:lp||K});
else if(q==2){if(lp)st(X-6,y-1,[".AAAAAAAAAAA","KKKKKKKKKKKK","AAAAAAAAAAA."],{K,A:lp});else L([[X-7,y+1],[X,y],[X+7,y+1]],K);st(X-9,y,["K................K"],{K})}
else if(lp)st(X-7,y-2,["...AAA.AAA....",".AAAAAAAAAADD.","KKKKKKKKKKKKKK","..AAAAAAAADD..","....APPAAD...."],{K,P,A:lp,D:AK});else{L([[X-8,y],[X-2,y+1],[X+7,y]],K);R(X-3,y+3,7,1,K)}
if(o.extra)o.extra(q)}oy=0}
const sh=(c,dc,y=84)=>{Q([[4,99],[6,y+9],[18,y+2],[33,y-3],[55,y-3],[70,y+2],[82,y+9],[84,99]],c,K);on([[60,y-4],[88,y],[88,99],[56,99],[66,y+8]],dc,[c])};
const v=(b,w,d)=>{Q([[X-w,78],[X+w,78],[X,d]],b);L([[X-w,79],[X,d]],K);L([[X+w,79],[X,d]],K)};
const specs=(c,w,h,y)=>{for(const s of[-1,1]){const x=X+s*10.5,p=[[x-w,y],[x+w,y],[x+w,y+h-3],[x+w-3,y+h],[x-w+3,y+h],[x-w,y+h-3]];Q(p,null,c);k.line(ox+x-w,oy+y+1,ox+x+w,oy+y+1,c);k.line(ox+x+s*w,oy+y+2,ox+X+s*19,oy+y+3,c)}k.line(ox+X-2,oy+y+2,ox+X+2,oy+y+2,c)};
person(6,{hw:18.5,jaw:12,chin:72,nw:9,brow:2.6,bc:AK,by:8,wear:(b,d)=>{sh(P,PT);v(b,8,91);for(const s of[-1,1])Q([[X+s*8,77],[X+s*18,86],[X+s*10,94],[X,89]],s<0?P:PT,K);k.line(ox+X,90,ox+X,99,K);for(let i=0;i<3;i++){L([[29+i,82],[39+i,99]],A);L([[57+i,82],[47+i,99]],AK)}L([[12,99],[15,92]],S);L([[76,99],[73,92]],K)},
front:()=>{M([[25,43],[23,28],[27,15],[34,9],[50,5],[63,13],[66,28],[63,43],[61,29],[56,24],[37,25],[31,22],[28,32]],A,K);on([[52,5],[69,14],[66,44],[61,40],[60,26],[52,18]],AK,[A]);lk([[32,21],[40,11],[56,10]],5,AP,K);lk([[37,24],[48,16],[61,22]],5,A,K);L([[34,10],[32,16],[31,21]],K);for(const[x,y]of[[-12,53],[-9,55],[-13,56],[9,54],[12,53]])R(X+x,y,1,1,A)}});
person(7,{hw:17.5,jaw:9,nw:6,lash:1,lip:A,brow:1.8,bc:S,back:()=>{M([[58,14],[72,15],[80,32],[78,56],[70,78],[63,74],[68,56],[65,36]],PT,K);lk([[66,20],[75,36],[70,66]],6,TD,K);L([[71,19],[77,38],[74,58]],K)},
wear:(b,d)=>{sh(A,AK);M([[31,77],[44,82],[57,77],[58,90],[44,96],[30,90]],P,K);v(b,6,88);k.line(ox+X,88,ox+X,99,K);for(let i=0;i<2;i++){L([[18+i,87],[12+i,99]],P);L([[70+i,87],[76+i,99]],PT)}},
front:()=>{M([[26,43],[23,28],[28,14],[44,8],[60,14],[65,28],[62,43],[60,31],[53,23],[42,20],[33,26],[28,33]],P,K);on([[50,8],[66,16],[64,42],[60,34],[56,24],[46,19]],TD,[P]);on([[26,30],[30,19],[40,17],[30,28]],PT,[P]);L([[28,27],[35,18],[50,14]],S);L([[34,24],[43,17],[60,18]],S);L([[45,20],[54,18],[63,26]],K);Q([[60,10],[64,9],[67,22],[63,24]],A,K)}});
person(8,{hw:17,jaw:8,nw:6,lash:1,lip:A,nobrow:1,ears:0,back:()=>{Q([[19,70],[18,38],[22,18],[34,6],[54,6],[66,18],[70,38],[69,70]],K);on([[20,68],[20,38],[24,22],[30,30],[27,68]],KB,[K]);L([[21,34],[20,50],[22,66]],T)},
wear:(b,d)=>{sh(B,BK);M([[32,70],[56,70],[58,85],[44,89],[30,85]],B,K);on([[46,68],[60,68],[60,90],[48,90]],BK,[B]);L([[31,75],[44,79],[57,75]],K);L([[31,80],[44,84],[57,80]],K);L([[14,99],[18,91]],K);L([[28,99],[30,94]],K)},
front:()=>{Q([[22,64],[22,26],[30,10],[44,5],[58,10],[66,26],[66,64],[61,64],[61,37],[27,37],[27,64]],K);on([[24,36],[24,24],[31,12],[44,7],[42,16],[34,24],[33,36]],KB,[K]);L([[29,24],[35,14],[46,9]],T);L([[33,28],[38,18],[48,13]],T);for(let x=31;x<60;x+=6)k.line(ox+x,31,ox+x,36,TK)},
extra:(q)=>specs(A,8,9,41)});
person(9,{hw:17.5,jaw:8.5,nw:6,lash:1,lip:A,brow:1.6,bc:S,by:9,lines:1,ears:0,back:()=>{M([[20,60],[18,32],[27,10],[44,4],[61,10],[70,32],[68,60],[60,64],[28,64]],PT,K);on([[56,6],[72,20],[70,64],[58,64],[62,30]],TK,[PT]);L([[22,34],[21,48],[25,60]],S)},
wear:(b,d)=>{sh(K,K);Q([[33,79],[55,79],[X,98]],P);v(b,7,89);for(const s of[-1,1])L([[X+s*11,80],[X+s*19,87],[X+s*13,90],[X+s,99]],s<0?P:PD);for(let i=0;i<8;i++)E(X-10.5+i*3,81+4*(1-Math.abs(i-3.5)/3.5),1,P);L([[12,99],[16,91]],S)},
front:()=>{M([[24,54],[20,32],[26,14],[42,5],[59,9],[68,25],[66,54],[62,36],[56,25],[48,16],[38,24],[29,30],[27,42]],P,K);on([[50,6],[70,20],[67,54],[62,38],[57,25],[49,14]],TD,[P]);lk([[26,40],[29,22],[46,8]],6,PT,K);L([[31,27],[38,17],[47,13]],S);L([[50,14],[59,21],[64,34]],K)},
extra:()=>{for(const s of[-1,1])E(X+s*19,58,2,P)}});

