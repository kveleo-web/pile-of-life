// 1. run_script on "feed-people", frame 0: six heads with necks, shoulders and one light
const K='outline',P='warm.3',T='plum.2',A='red',B='screen.2',S='plum.3',PT='plum.6',PD='plum.4',TD='plum.5',TK='warm.0',AK='ink.0',AP='pink',BK='screen.1',BP='screen.3';
let X=0;
const R=(x,y,w,h,c)=>k.rect(X+x,y,X+x+w-1,y+h-1,c,{filled:true}),D=(x,y,c)=>k.px(X+x,y,c);
const sm=p=>{const L=p.length,n=Math.max(2,Math.floor(62/L)),o=[],g=i=>p[(i+L)%L];for(let i=0;i<L;i++)for(let j=0;j<n;j++){const t=j/n,a=g(i-1),b=g(i),c=g(i+1),d=g(i+2);o.push([0,1].map(q=>.5*(2*b[q]+(c[q]-a[q])*t+(2*a[q]-5*b[q]+4*c[q]-d[q])*t*t+(3*b[q]-a[q]-3*c[q]+d[q])*t*t*t)))}return o.map(([x,y])=>[x+X,y])};
const M=(p,c,l=K)=>{const q=sm(p);if(c)k.polygon(q,c);if(l)k.polygon(q,l,{filled:false})},V=(p,c)=>k.curve(p.map(([x,y])=>[x+X,y]),c),W=(a,b,c,d,e)=>k.line(X+a,b,X+c,d,e);
const Q=(p,c,l=K)=>{const q=p.map(([x,y])=>[x+X,y]);if(c)k.polygon(q,c);if(l)k.polygon(q,l,{filled:false})};
const HEAD=[[36,10],[45,12],[51,20],[52,31],[50,41],[44,50],[37,54],[30,51],[23,42],[21,31],[22,20],[27,12]];
function person(i,o){X=i*72;const s=o.s,sh=o.sh,ln=o.ln||K;
 if(o.back)o.back();
 // shoulders and clothes
 M([[36,60],[52,61],[63,65],[68,74],[36,76],[4,74],[9,65],[20,61]],o.top);Q([[46,60],[53,61],[63,65],[68,72],[50,72]],o.topS,null);V([[52,61],[63,65],[68,73]],K);
 // neck, with the jaw's shadow on it
 Q([[29,46],[45,46],[46,61],[37,66],[28,61]],s);Q([[30,50],[45,48],[45,58],[38,57]],sh,null);
 if(o.collar)o.collar();
 if(o.ears!==false){for(const e of[20,53]){M([[e,28],[e+2,31],[e+1,37],[e-1,38],[e-2,31]],s);D(e,33,ln)}}
 M(HEAD,s);
 // shade: temple, cheek, under the lip
 Q([[46,14],[50,20],[51,31],[49,41],[44,49],[39,52],[43,44],[46,36],[44,28],[47,22]],sh,null);
 // eyes: lid, white, iris, crease
 for(const e of[25,39]){const w=9;if(o.glasses)continue;
  R(e+1,30,7,4,K);R(e+1,31,7,2,'warm.3');if(s==T)R(e+1,31,7,2,'warm.3');R(e+3,30,3,4,K);D(e+3,31,'warm.3');R(e+1,33,1,1,s);R(e+7,33,1,1,s);W(e,30,e+8,30,K);D(e-(e<30?1:-9),29+(o.wing?0:1),K);W(e+2,27,e+7,27,s==T?K:sh);if(o.bags)W(e+2,36,e+6,36,s==T?K:PD)}
 const bw=o.brow||[[24,25,28,22,34,24],[39,24,44,22,49,25]];for(const b of bw){W(b[0],b[1],b[2],b[3],K);W(b[2],b[3],b[4],b[5],K);if(o.thick){W(b[0],b[1]+1,b[2],b[3]+1,K);W(b[2],b[3]+1,b[4],b[5]+1,K)}}
 // nose: one side in shade, a tip, nostrils
 V([[38,27],[39,34],[41,39]],s==T?K:sh==PD?T:sh);R(34,40,2,1,K);R(39,40,2,1,K);W(36,41,38,41,ln);D(41,39,K);
 o.mouth();
 if(o.front)o.front();
 if(o.over)o.over();
}
const smile=(lip,teeth=P)=>{Q([[29,44],[33,45],[37,45],[41,45],[45,44],[42,48],[37,50],[32,48]],K);Q([[31,45],[43,45],[41,47],[33,47]],teeth,null);if(lip){W(32,43,36,42,lip);W(38,42,43,43,lip);W(33,49,41,49,lip);W(35,50,39,50,lip)}};
const flat=(c)=>{W(31,46,43,45,K);if(c){R(33,44,8,1,c);R(33,47,8,2,c)}else W(34,49,40,49,TD)};
// a: long dark hair, hoops, polished
person(0,{s:P,sh:PT,top:P,topS:PT,wing:1,back(){M([[36,4],[50,7],[58,20],[59,40],[62,58],[54,66],[18,66],[10,58],[13,40],[14,20],[22,7]],K);V([[14,34],[13,48],[16,62]],T);V([[57,30],[58,46],[56,60]],T)},ears:false,
 collar(){V([[27,62],[36,68],[47,62]],K);V([[28,60],[37,65],[46,60]],A)},mouth(){smile(A)},
 front(){Q([[36,7],[47,9],[54,20],[54,36],[50,27],[44,17],[36,11]],K,null);Q([[36,7],[25,9],[18,20],[17,38],[22,28],[27,17],[36,11]],K,null);V([[33,8],[25,13],[20,24]],S);V([[30,8],[23,14],[18,26]],T);V([[40,8],[48,14],[52,24]],T);W(36,5,36,10,T);for(const x of[18,54]){k.ellipse(X+x-3,42,X+x+3,49,A,{filled:false})}}});
// b: cropped hair, stubble, crew neck; says "honestly"
person(1,{s:P,sh:PD,top:T,topS:TK,thick:1,brow:[[24,25,28,23,34,24],[39,24,45,22,49,25]],collar(){V([[26,60],[37,67],[47,60]],K);V([[25,62],[37,69],[48,62]],S)},mouth(){flat()},
 front(){for(let y=42;y<54;y++)for(let x=23;x<51;x++)if((x+y)%2==0&&(x*3+y)%4&&k.get(X+x,y)!=K&&k.get(X+x,y)&&!(y<48&&x>29&&x<45)&&Math.hypot((x-36.5)/14,(y-34)/19.5)<1)D(x,y,T);
 Q([[21,30],[20,18],[25,9],[36,5],[47,8],[53,17],[53,30],[50,24],[47,17],[38,14],[28,16],[23,22]],T);V([[25,14],[33,9],[42,9]],S);V([[27,16],[35,12],[45,12]],K);V([[40,8],[48,12],[51,20]],K);R(21,24,2,8,T);R(51,24,2,8,TK)}});
// c: braids over one shoulder, big sunglasses indoors
person(2,{s:T,sh:TK,top:A,topS:AK,glasses:1,back(){M([[36,4],[49,8],[55,20],[56,38],[52,48],[20,48],[16,38],[17,20],[23,8]],K)},
 collar(){Q([[25,60],[32,61],[37,70],[30,72],[18,72]],AP,K);Q([[49,60],[43,61],[37,70],[44,72],[58,72]],A,K);V([[29,58],[37,64],[45,58]],P)},mouth(){W(31,46,43,46,K);Q([[32,45],[36,43],[38,43],[42,45]],A,K);Q([[32,47],[42,47],[39,50],[35,50]],A,K);W(35,48,37,48,AP)},
 front(){Q([[21,26],[20,16],[27,8],[37,6],[47,9],[53,18],[53,27],[48,17],[40,12],[34,12],[26,17]],K,null);for(const p of[[[36,6],[28,11],[22,22]],[[33,6],[25,11],[20,20]],[[39,6],[47,11],[51,20]],[[42,7],[49,13],[53,24]]])V(p,T)},
 over(){for(const e of[22,39]){Q([[e,28],[e+13,28],[e+13,34],[e+9,39],[e+4,39],[e,34]],K);W(e+3,35,e+8,30,P);W(e+5,36,e+9,32,S)}R(34,29,6,2,K);
 for(let i=0;i<8;i++){const y=30+i*5;k.ellipse(X+13,y,X+19,y+5,K,{filled:true});W(14,y+3,17,y+1,T);if(i%3==2)R(13,y+4,7,2,A);k.ellipse(X+18,y+2,X+23,y+7,K,{filled:true});W(19,y+5,21,y+3,TD)}}});
// d: long pale hair with a fringe, a knitted neck
person(3,{s:P,sh:PT,top:BP,topS:B,back(){M([[36,4],[49,7],[57,18],[58,36],[61,54],[56,66],[16,66],[11,54],[14,36],[15,18],[23,7]],P);Q([[53,24],[57,34],[60,54],[55,65],[48,64]],PD,null);V([[17,30],[16,46],[19,62]],PD);V([[56,30],[55,48],[52,64]],K)},ears:false,
 collar(){M([[27,56],[37,59],[47,56],[49,63],[37,68],[25,63]],BP);for(let x=29;x<48;x+=4)W(x,59,x,64,B)},mouth(){smile(AP)},
 front(){M([[36,6],[46,8],[53,17],[54,29],[49,24],[44,25],[37,23],[30,25],[24,24],[19,30],[19,17],[26,8]],P);for(const p of[[[34,7],[29,14],[28,23]],[[37,7],[36,15],[37,22]],[[41,8],[45,15],[45,24]],[[46,10],[50,17],[51,25]]])V(p,PD);Q([[47,10],[53,18],[53,27],[49,23]],PD,null);W(20,20,24,12,PD);for(const p of[[[18,30],[18,44],[22,58]],[[54,30],[55,44],[52,58]]])V(p,K)}});
// e: short fade, square shoulders, a shirt with no tie
person(4,{s:S,sh:TD,top:P,topS:PT,thick:1,brow:[[24,24,29,23,34,25],[39,25,44,23,49,24]],collar(){Q([[27,58],[37,69],[27,72],[21,62]],P);Q([[47,58],[37,69],[47,72],[53,62]],PT);W(37,69,37,72,K)},mouth(){W(31,46,43,45,K);W(33,48,41,48,TD);D(44,44,K)},
 front(){Q([[21,25],[21,14],[27,7],[38,5],[48,8],[53,15],[53,25],[50,20],[48,15],[37,14],[27,15],[23,20]],K);V([[26,11],[34,8],[42,8]],T);for(let y=16;y<30;y+=2){D(22,y,K);D(51,y,K);D(23,y+1,K);D(50,y+1,K)}}});
// f: soft side parting, small smile, hoodie
person(5,{s:P,sh:PT,top:B,topS:BK,collar(){M([[24,56],[30,62],[37,66],[45,62],[50,56],[55,63],[46,71],[37,73],[28,71],[19,63]],B);W(33,66,32,72,P);W(42,66,43,72,P)},mouth(){V([[30,45],[37,48],[44,44]],K);W(34,50,40,50,PD);D(45,43,K)},
 front(){M([[20,28],[17,18],[22,8],[34,4],[47,6],[55,15],[55,28],[51,24],[48,17],[40,18],[31,15],[26,19]],T);Q([[46,8],[53,15],[54,26],[50,22],[47,16]],TK,null);for(const p of[[[30,7],[38,13],[47,15]],[[27,8],[22,14],[20,22]],[[34,6],[43,10],[51,17]]])V(p,S);V([[30,6],[28,12],[26,18]],K);for(const [x,y] of[[27,38],[30,39],[43,38],[46,39],[29,37]])D(x,y,T)}});

// 2. run_script on "feed-people", frame 0: real smiles, a real plait, calmer stubble
const K='outline',P='warm.3',T='plum.2',A='red',S='plum.3',PT='plum.6',PD='plum.4';
let X=0;const R=(x,y,w,h,c)=>k.rect(X+x,y,X+x+w-1,y+h-1,c,{filled:true});
const Q=(p,c)=>k.polygon(p.map(([x,y])=>[x+X,y]),c),W=(a,b,c,d,e)=>k.line(X+a,b,X+c,d,e);
for(const [x0,lip] of [[0,A],[216,'pink']]){X=x0;
 for(let y=42;y<=51;y++){const hw=y<45?15:y<48?12:y<50?9:7;for(let x=37-hw;x<=37+hw;x++){const cur=k.get(X+x,y);if(y>=48&&(cur==K)&&(x<32||x>42))continue;if(y<46&&(x<25||x>48))continue;R(x,y,1,1,x>=46-Math.max(0,y-42)*.55?PT:P)}}
 // closed upper lip, a strip of teeth, a fuller lower lip
 W(30,43,31,44,K);W(43,44,44,43,K);R(32,44,11,1,K);R(34,43,3,1,lip);R(38,43,3,1,lip);
 R(32,45,11,2,'warm.3');R(32,45,1,2,K);R(42,45,1,2,K);R(33,47,9,1,K);R(33,46,1,1,K);R(41,46,1,1,K);
 R(34,48,7,1,lip);R(35,49,5,1,lip);R(35,51,5,1,PD);}
X=72;for(let y=41;y<54;y++)for(let x=22;x<52;x++)if(k.get(X+x,y)==T)R(x,y,1,1,x>=46-Math.max(0,y-42)*.55?PD:P);
for(let y=41;y<54;y++)for(let x=24;x<50;x++){const c=k.get(X+x,y);if((c==P||c==PD)&&y%2==0&&(x+(y>>1))%2==0&&!(y<49&&x>28&&x<46)&&Math.hypot((x-36.5)/13.5,(y-34)/18.5)<1)R(x,y,1,1,T)}
X=144;R(13,30,11,42,K);for(let i=0;i<7;i++){const y=30+i*6;R(12,y+1,13,4,K);for(const o of [0,2]){W(13,y+o,17,y+3+o,o?S:T);W(23,y+o,19,y+3+o,T)}}
R(13,64,11,2,A);R(14,66,9,6,K);W(16,67,16,71,T);W(20,67,20,71,T);

