// 1. run_script on "skies", frame 0: one street, six times of day
const K='outline',P='warm.3',T='plum.2',A='red',B='screen.2',S='plum.3',PT='plum.6',PD='plum.4',TD='plum.5',TK='warm.0',AK='ink.0',AP='pink',AD='mood.4',BK='screen.1',BP='screen.3',KB='mood.0',PB='screen.4';
let X=0;const R=(x,y,w,h,c)=>{const a=Math.max(0,x),b=Math.max(0,y),e=Math.min(120,x+w),f=Math.min(126,y+h);if(e>a&&f>b)k.rect(X+a,b,X+e-1,f-1,c,{filled:true})};
const cx=x=>X+Math.max(0,Math.min(119,Math.round(x))),cy=y=>Math.max(0,Math.min(125,Math.round(y)));
const t=p=>p.map(([x,y])=>[cx(x),cy(y)]),Q=(p,c,l=K)=>{if(c)k.polygon(t(p),c);if(l)k.polygon(t(p),l,{filled:false})},W=(a,b,c,d,e)=>k.line(cx(a),cy(b),cx(c),cy(d),e),V=(p,c)=>k.curve(t(p),c),E=(x,y,r,c)=>k.disc(X+x,y,r,c);
const Z=[
 {n:'morning',sky:[BP,PB,P],far:PT,mid:PD,wall:A,shade:AK,slab:P,ss:PT,win:B,lit:0,cl:P,ink:K},
 {n:'day',sky:[B,BP,PB],far:BP,mid:PT,wall:A,shade:AK,slab:P,ss:PT,win:K,lit:0,cl:P,ink:K},
 {n:'gold',sky:[A,AP,AD],far:AP,mid:TD,wall:T,shade:TK,slab:AD,ss:PD,win:K,lit:3,cl:P,ink:K},
 {n:'dusk',sky:[BK,B,AP],far:BK,mid:T,wall:TK,shade:K,slab:S,ss:T,win:K,lit:5,cl:BK,ink:K},
 {n:'night',sky:[K,KB,BK],far:KB,mid:K,wall:T,shade:K,slab:T,ss:TK,win:K,lit:4,cl:K,ink:K},
 {n:'rain',sky:[S,TD,PD],far:TD,mid:S,wall:T,shade:K,slab:PD,ss:S,win:K,lit:3,cl:T,ink:K}];
Z.forEach((z,i)=>{X=i*120;const night=z.n=='night',rain=z.n=='rain';const lit=(a,b)=>z.lit&&(a*7+b*5+a*b*3)%11<z.lit;
 R(0,0,120,30,z.sky[0]);R(0,30,120,24,z.sky[1]);R(0,54,120,72,z.sky[2]);
 for(let x=0;x<120;x++){if(x%3)R(x,30,1,1,z.sky[0]);if(x%4==1)R(x,32,1,1,z.sky[0]);if(x%3)R(x,54,1,1,z.sky[1]);if(x%4==1)R(x,56,1,1,z.sky[1])}
 // sun, moon, stars
 if(z.n=='morning'){E(50,56,10,K);E(50,56,9,A);R(41,54,19,1,AP);R(42,58,17,1,AP);R(43,62,15,1,AP)}
 if(z.n=='day'){E(84,14,8,P)}
 if(z.n=='gold'){E(50,50,13,P);R(38,48,25,1,AP);R(38,53,25,1,AP);R(39,57,23,1,A)}
 if(z.n=='dusk'){E(26,12,1,P);R(80,8,1,1,P);R(47,20,1,1,P)}
 if(night){E(28,17,9,P);E(25,14,2,PT);E(31,20,2,PT);R(29,12,2,1,PT);for(const [a,b] of[[47,6],[52,24],[70,10],[78,30],[88,6],[96,18],[68,34],[104,10],[44,33],[14,34]]){R(a,b,1,1,P)}R(87,7,3,1,P);R(88,6,1,3,P)}
 // clouds: flat underneath, lit from the upper left
 const cloud=(x,y,s,c,sh)=>{for(const [a,b,r] of[[4,0,4],[10,-3,6],[17,-1,5],[23,1,3]])k.disc(X+Math.max(8,Math.min(111,x+a*s)),y+b*s,Math.round(r*s),c);R(x,y+1,Math.round(28*s),Math.round(4*s),c);R(x+2,y+Math.round(4*s),Math.round(26*s),1,sh);R(x+Math.round(14*s),y+Math.round(2*s),Math.round(12*s),2,sh)};
 if(z.n=='day'){cloud(14,20,1,P,PT);cloud(70,32,.8,P,PT)}if(z.n=='morning'){cloud(68,14,.8,P,PT);R(12,24,26,2,P);R(18,27,30,1,P)}
 if(z.n=='gold'){R(10,16,34,2,P);R(16,19,40,1,AP);R(66,24,40,2,P);R(70,12,22,1,AP)}
 if(z.n=='dusk'){R(8,26,40,2,KB);R(20,29,34,1,KB);R(68,20,34,2,KB);R(66,34,24,1,A)}
 if(rain){cloud(8,12,1.1,T,K);cloud(62,14,1.2,T,K);cloud(36,26,.8,S,T)}
 // far skyline in the gap
 let x=36;for(const [w,h] of[[8,30],[6,42],[9,26],[7,36],[10,31],[6,46],[9,28],[8,38]]){R(x,114-h-10,w,60,z.far);R(x,114-h-10,1,60,z.mid);if(z.lit)for(let b=112-h;b<112;b+=4)if((b+x)%3==0)R(x+3,b-6,1,2,P);x+=w}
 // middle: roofs, a water tower with legs, a chimney
 R(38,86,36,40,z.mid);R(38,86,36,1,K);R(38,86,1,40,K);R(73,86,1,40,K);R(39,87,34,2,z.ss);for(let r=0;r<4;r++)for(let c=0;c<4;c++){const l=lit(c+2,r+4);R(43+c*7,92+r*7,4,4,K);R(44+c*7,93+r*7,3,3,l?P:z.win==K?T:z.win)}
 Q([[45,70],[52,64],[59,70]],z.shade);R(46,70,13,9,K);R(47,71,11,7,z.wall);R(47,73,11,1,K);R(47,76,11,1,K);R(55,71,3,7,z.shade);for(const a of[47,52,57])R(a,79,1,7,K);W(47,85,57,79,K);R(66,78,5,8,K);R(67,79,3,7,z.wall);
 // left: a tenement with balconies, washing, a dish
 R(0,58,36,68,z.wall);R(28,58,8,68,z.shade);R(0,57,37,2,K);R(35,58,1,68,K);R(0,60,36,1,z.ss);R(4,50,6,8,K);R(5,51,4,7,z.shade);R(19,53,1,5,K);Q([[20,48],[26,51],[21,55]],P);
 for(let f=0;f<4;f++){const y=64+f*15;for(let c=0;c<3;c++){const l=lit(c+f*2,f+1);R(2+c*9,y,7,9,K);R(3+c*9,y+1,5,8,l?P:z.win==K?T:z.win);R(5+c*9,y+1,1,8,K);if(!l)R(3+c*9,y+1,2,2,night?T:BP)}
  R(0,y+9,28,1,K);for(let a=1;a<28;a+=2)R(a,y+10,1,3,K);R(0,y+13,28,1,K);if(!night&&!rain&&f%2==1){for(const [a,c] of[[3,P],[8,B],[13,P],[18,K]])R(a,y+10,4,4,c)}}
 // right: the white slab; the grid the lamp in the game walks along
 R(84,36,36,90,z.slab);R(84,36,8,90,z.ss);R(83,35,37,2,K);R(83,35,1,91,K);R(91,37,1,89,z.n=='day'||z.n=='morning'?PD:K);R(92,38,28,1,z.ss);
 for(let r=0;r<11;r++)for(let c=0;c<4;c++){const l=lit(c+3,r);R(94+c*7,44+r*7,4,4,l?P:K);if(l)R(94+c*7,47+r*7,4,1,AD);else if(!night)R(94+c*7,44+r*7,2,1,z.win==B?B:S)}
 for(let r=0;r<8;r++)R(86,46+r*9,3,5,K);
 R(99,28,12,7,K);R(100,29,10,6,z.ss);R(105,14,1,14,K);R(102,17,7,1,K);R(103,21,5,1,K);R(105,13,1,1,A);if(night||z.n=='dusk')R(104,12,3,3,A);
 // wires and who sits on them
 V([[0,30],[30,38],[60,39],[90,33],[119,24]],K);V([[0,36],[30,42],[60,42],[92,36]],K);for(const a of[69,74,78]){R(a,36,3,2,K);R(a+2,35,1,1,K);R(a-1,37,1,1,K)}
 if(rain)for(let a=0;a<120;a+=2)R(a,57,1,1,P);});

