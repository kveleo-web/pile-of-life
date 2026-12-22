// 1. run_script on "phone", frame 0: the case: bevelled frame, speaker, camera, side keys, a chipped corner, company sticker
const K='outline',P='warm.3',T='plum.2',A='red',B='screen.2',PT='plum.6',PD='plum.4',TD='plum.5',AK='ink.0';
const R=(x,y,w,h,c)=>k.rect(x,y,x+w-1,y+h-1,c,{filled:true});
const body=(g,c)=>{const x=g,y=g,w=292-2*g,h=430-2*g;for(const [i,d] of [[0,5],[1,3],[2,2],[3,1],[4,1]]){R(x+d,y+i,w-2*d,1,c);R(x+d,y+h-1-i,w-2*d,1,c)}R(x,y+5,w,h-10,c)};
body(0,K);body(1,PT);
// light from the upper left: paper on the top and left edge, tone on the right and at the chin
R(6,1,278,2,P);R(1,6,2,414,P);R(288,8,3,412,T);R(289,8,1,412,PD);R(8,427,276,2,T);R(3,4,3,2,P);
R(4,9,1,412,K);R(287,9,1,412,K);R(5,8,282,1,K);R(5,421,282,1,K);
// glass edge
R(5,9,282,412,K);
// speaker slot, front camera, a tiny light
R(118,4,56,3,K);for(let x=120;x<172;x+=3)R(x,5,2,1,T);R(184,3,5,5,K);R(185,4,3,3,B);R(185,4,1,1,P);R(104,5,3,2,A);
// chin: home bar, asset sticker, a screw
R(122,424,48,2,K);R(20,422,44,6,P);R(20,422,44,1,K);R(23,424,3,3,A);for(const [x,w] of[[29,8],[39,3],[44,9],[55,5]])R(x,425,w,1,K);R(270,424,3,3,K);R(271,425,1,1,P);
// side keys show as notches in the frame
for(const [y,h] of[[92,30],[128,30]]){R(0,y,3,h,K);R(1,y+1,1,h-2,A)}R(289,110,3,44,K);R(290,111,1,42,P);
// it was dropped in the lift in March: a chip in the top right corner, two cracks in the bezel
k.line(278,1,283,5,K);k.line(283,5,281,8,K);k.line(283,5,290,12,K);R(284,2,4,2,T);R(287,4,3,3,K);
R(6,12,280,408,K);

