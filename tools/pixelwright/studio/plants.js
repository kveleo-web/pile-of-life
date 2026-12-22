// 1. run_script on "plants", frame 0: an agave, a monstera and an avocado, five states each
const K='outline',P='warm.3',T='plum.2',A='red',B='screen.2',PT='plum.6',PD='plum.4',TK='warm.0',AK='ink.0',AP='pink',BK='screen.1',KB='mood.0',BP='screen.3';
let ox=0,oy=0;k.rect(0,0,319,263,'transparent',{filled:true});
const cl=(v,a,b)=>Math.max(a,Math.min(b,v)),O=q=>q.map(([x,y])=>[cl(x,0,63)+ox,cl(y,0,87)+oy]);
const C=(p)=>{const n=Math.max(2,Math.floor(62/p.length)),L=p.length,o=[],g=i=>p[(i+L)%L];for(let i=0;i<L;i++)for(let j=0;j<n;j++){const t=j/n,a=g(i-1),b=g(i),c=g(i+1),d=g(i+2);o.push([0,1].map(q=>.5*(2*b[q]+(c[q]-a[q])*t+(2*a[q]-5*b[q]+4*c[q]-d[q])*t*t+(3*b[q]-a[q]-3*c[q]+d[q])*t*t*t)))}return o};
const Q=(p,c,l=K)=>{const q=O(p);if(c)k.polygon(q,c);if(l)k.polygon(q,l,{filled:false})},M=(p,c,l=K)=>Q(C(p),c,l),L=(p,c)=>k.curve(O(p),c);
const pot=(c,d)=>{Q([[16,58],[47,58],[43,85],[41,87],[22,87],[20,85]],c);Q([[37,59],[46,59],[42,85],[40,86],[35,86]],d,null);Q([[13,51],[50,51],[50,59],[13,59]],c);Q([[40,52],[49,52],[49,58],[39,58]],d,null);k.rect(16+ox,60+oy,46+ox,60+oy,K);k.rect(15+ox,52+oy,48+ox,52+oy,K);};
// a leaf from (x,y) out at angle a, length n, width w; lit half, dark half, a rib
const leaf=(x,y,a,n,w,c,d,rib,pt=.55,e=K)=>{const s=Math.sin(a),o=-Math.cos(a),v=(t,u)=>[x+s*n*t-o*u,y+o*n*t+s*u];
 const l=[v(0,0),v(.25,-w*.7),v(pt,-w),v(.85,-w*.5),v(1,0)],r=[v(1,0),v(.85,w*.5),v(pt,w),v(.25,w*.7),v(0,0)];
 M([...l,...r.slice(1,4)],c,null);Q([...r,v(.5,0)],d,null);k.polygon(O(C([...l,...r.slice(1,4)])),e,{filled:false});if(rib)L([v(.05,0),v(.5,0),v(.88,0)],rib)};
const blade=(a,n,w,c,d)=>{const x=32,y=52,s=Math.sin(a),o=-Math.cos(a),v=(t,u)=>[x+s*n*t-o*u,y+o*n*t+s*u-Math.sin(t*3.14)*Math.abs(a)*3];Q([v(0,-w*.6),v(.35,-w),v(1,0),v(.35,w),v(0,w*.6)],c,P);Q([v(0,0),v(.35,0),v(1,0),v(.35,w),v(0,w*.6)],d,null);L([v(.05,0),v(.5,0),v(.9,0)],c==B?BP:P)};
for(let s=0;s<5;s++){
 // agave
 ox=s*64;oy=0;const c=[TK,AP,A,B,B][s],d=[K,AK,AK,BK,BK][s];
 if(s==0){for(const [a,n] of[[-.35,16],[.05,24],[.45,14]])blade(a,n,3,TK,K)}
 else{const n=[0,24,34,42,46][s],m=[0,1.75,1.35,1.2,1.25][s],q=[0,4,5,5,6][s];for(let i=q;i>=1;i--)for(const g of[-1,1])blade(g*m*i/q,n*(1-.2*i/q),5,c,d);blade(0,n,5,c,d)}
 pot(P,PT);if(s<2){M([[3,85],[8,82],[13,85],[8,87]],TK);M([[50,86],[55,83],[61,85],[56,87]],TK)}
 // monstera
 oy=88;const mon=(x,y,a,z,c,d)=>{L([[32,52],[32+(x-32)*.4,38],[x,y]],K);L([[33,52],[33+(x-32)*.4,38],[x+1,y]],P);
  const s=Math.sin(a),o=-Math.cos(a),v=(t,u)=>[x+s*z*t-o*u*z,y+o*z*t+s*u*z];const sh=[v(-.35,-.3),v(-.45,-.6),v(0,-.85),v(.6,-.7),v(1.05,-.3),v(1.3,0),v(1.05,.3),v(.6,.7),v(0,.85),v(-.45,.6),v(-.35,.3),v(0,0)];
  Q(C(sh),c,null);Q([v(0,0),v(-.35,.3),v(-.45,.6),v(0,.8),v(.6,.65),v(1.05,.3),v(1.3,0)],d,null);k.polygon(O(C(sh)),P,{filled:false});
  for(const g of[-1,1])for(const t of[.05,.42,.76]){Q([v(t+.1,g*.25),v(t+.34,g*.95),v(t+.2,g*.95)],'transparent',null);L([v(t+.1,g*.25),v(t+.22,g*.6)],P)}L([v(0,0),v(.6,0),v(1.2,0)],P)};
 const D=[[],[[14,36,-1.9,12,A,AK],[50,38,1.9,11,AP,A]],[[14,30,-1.1,14,A,AK],[50,32,1.2,13,A,AK],[33,18,0,13,AP,A]],[[12,30,-1,16,B,BK],[52,31,1,15,B,BK],[32,18,.05,15,B,BK]],[[11,36,-1.4,16,B,BK],[53,36,1.4,16,B,BK],[17,18,-.5,15,B,BK],[47,19,.55,15,B,BK],[32,13,0,12,B,BK]]][s];
 if(s<2){L([[31,52],[29,42],[31,32]],K);L([[35,52],[37,44],[36,38]],K);L([[32,52],[30,42],[32,32]],TK)}
 D.forEach(q=>mon(...q));pot(P,PT);if(s<2){M([[4,85],[9,81],[14,84],[9,87]],A);if(!s)M([[50,86],[56,82],[61,86]],AP)}
 // avocado, still on its toothpicks' memory
 oy=176;const top=[30,24,18,12,8][s];k.rect(31+ox,top+oy,33+ox,52+oy,K);k.rect(32+ox,top+oy,32+ox,52+oy,TK);
 const V=[[],[[1,2.2],[0,-2.4]],[[0,-1.9],[1,1.9],[2,-1.4],[2,1.7]],[[0,-1.6],[0,1.6],[1,-1.2],[1,1.2],[2,-.6],[2,.5]],[[0,-1.75],[0,1.75],[1,-1.35],[1,1.35],[2,-.95],[2,.95],[3,-.3],[3,.35]]][s];
 V.forEach(([t,a])=>leaf(32,[42,34,26,20][t]-(s>3?4*(t>1):0),a,s<3?17:21,s<3?4:5,s<2?AP:s<3?A:B,s<3?AK:BK,P,.5,s<3?K:P));
 pot(P,PT);M([[25,52],[26,45],[32,42],[38,45],[39,52]],TK);M([[27,50],[28,46],[31,44],[31,51]],T,null);if(s<2)M([[4,85],[10,82],[15,85],[9,87]],A)}

