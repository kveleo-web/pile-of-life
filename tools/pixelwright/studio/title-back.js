// 1. run_script on "title-back", frame all: office towers with the lights on, a wall clock at 8:59
const K='outline',P='warm.3',T='plum.2',A='red',B='screen.2',AK='ink.0',PT='plum.6',PD='plum.4',BK='screen.1',TK='warm.0';
const D=f.frame*840,R=(x,y,w,h,c)=>{const a=Math.max(0,x-D),b=Math.min(839,x+w-1-D);if(a<=b)k.rect(a,y,b,y+h-1,c,{filled:true})};
const PG=(p,c)=>k.polygon(p.map(([x,y])=>[x-D,y]),c);
k.rect(0,0,839,719,A,{filled:true});
// far towers, dark red, no detail: only their outline matters
for(const[x,y,w]of[[0,250,120],[150,180,90],[262,268,110],[400,214,80],[520,276,90],[1010,240,90],[1130,190,100],[1270,262,90],[1390,206,80],[1500,250,120]])R(x,y,w,480,AK);
// near towers: black, windows in straight rows, most of them still lit
const rnd=(a,b)=>{const s=Math.sin(a*127.1+b*311.7)*43758.5;return s-Math.floor(s)};
const tower=(x,y,w,cw,ch,gx,gy,lit,id)=>{R(x,y,w,720-y,K);R(x,y,w,2,P);R(x,y,2,720-y,P);
 const n=Math.floor((w-14)/gx),x0=x+Math.floor((w-(n*gx-(gx-cw)))/2);
 for(let r=0;y+14+r*gy<700;r++)for(let i=0;i<n;i++){const X=x0+i*gx,Y=y+14+r*gy,q=rnd(i+id*17,r+id*5);
  if(q<lit){R(X,Y,cw,ch,P);if(q<lit*.16&&cw>9){R(X+cw/2-2,Y+ch-6,5,6,K);R(X+cw/2-1,Y+ch-9,3,3,K)}else if(q<lit*.3)R(X,Y,cw,Math.floor(ch/2),T);else if(q<lit*.42)R(X,Y+ch-3,cw,3,T)}
  else if(q>.965)R(X,Y,cw,ch,A);else R(X,Y,cw,ch,BK)}};
tower(40,300,150,12,14,20,24,.62,1);tower(214,226,128,9,10,15,18,.5,2);tower(366,318,120,14,10,21,19,.66,3);tower(508,250,140,11,14,18,24,.55,4);
tower(1034,276,136,12,12,19,21,.6,5);tower(1194,232,120,9,12,15,20,.5,6);tower(1336,308,146,14,12,22,22,.66,7);tower(1500,258,150,11,12,18,20,.5,8);
// roofs: a tank, masts, a sign frame
R(252,196,4,30,K);R(282,196,4,30,K);R(246,178,46,20,K);R(246,178,46,2,P);PG([[244,178],[269,164],[294,178]],K);
R(574,190,3,60,K);R(570,206,11,2,K);R(572,186,7,5,P);R(1250,170,3,62,K);R(1245,186,13,2,K);R(1249,166,5,5,P);
R(80,282,60,18,K);R(80,282,60,2,P);R(1380,290,40,18,K);R(1380,290,40,2,P);
// the clock
const cx=840-D,cy=334,E=(r,c)=>k.disc(cx,cy,r,c);
E(150,K);E(146,P);E(141,K);E(138,P);
// a hard shadow inside the rim, light from the left
for(let y=-137;y<=137;y++){const h=Math.sqrt(137*137-y*y),s=Math.sqrt(Math.max(0,137*137-(y+5)*(y+5)));const a=Math.max(-h,s-9);k.line(cx+Math.round(Math.min(a,h)),cy+y,cx+Math.round(h),cy+y,PT)}
const bar=(a,r0,r1,w,c)=>{const s=Math.sin(a),o=-Math.cos(a),n=[-o*w/2,s*w/2];k.polygon([[cx+s*r0+n[0],cy+o*r0+n[1]],[cx+s*r1+n[0],cy+o*r1+n[1]],[cx+s*r1-n[0],cy+o*r1-n[1]],[cx+s*r0-n[0],cy+o*r0-n[1]]],c)};
for(let i=0;i<60;i++){const a=i*Math.PI/30;if(i%5==0)bar(a,i%15==0?102:110,131,i%15==0?9:6,K);else bar(a,125,131,2,K)}
bar(Math.PI*2*(8+59/60)/12,-18,76,10,K);bar(Math.PI*2*59/60,-24,112,7,K);bar(Math.PI*2*57/60,-30,120,2,A);E(8,K);E(4,A);

// 2. run_script on "title-back", frame all: halftone: a dotted glow round the clock, a shaded clock face, towers catching the red
const P='warm.3',PT='plum.6',PD='plum.4',A='red',AP='pink',GL='mood.4';const D=f.frame*840,cx=840-D,cy=334;
for(let y=cy-206;y<=cy+206;y++){const h=y-cy,w=Math.floor(Math.sqrt(206*206-h*h));let run=null,x0=0;const a=Math.max(0,cx-w),b=Math.min(839,cx+w);
for(let x=a;x<=b+1;x++){let to=null;if(x<=b){const d=Math.hypot(x-cx,h);const c=k.get(x,y);if(c===A&&d>150)to=d<176?AP:GL;else if(c===P&&d<146){const s=(x-cx)*.75+h*.6;to=s>98?PD:s>42?PT:null}}
if(to!==run){if(run)k.line(x0,y,x-1,y,run);run=to;x0=x}}}

