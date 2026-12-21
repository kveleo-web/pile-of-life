const C={k:"outline",r:"red",p:"warm.3"};const X=298,Y=23;
k.rect(297,22,430,71,"outline");
const D=["19k1p1r1p1r1p1r27p1r6k1p1r1p1r1p1r1p", "16k1p1r1p1r1p1r31p6k7p", "14k1r1p1r1p1r33p7k1p1r1p1r1p1r1p", "11k1r1p1r1p1r36p7k7p", "9k1p1r1p1r39p7k1p1r1p1r1p1r1p", "8k1p1r8p2k17p2k13p7k7p", "8k1r5p4k21p4k8p8k1p1r1p1r1p1r1p", "7k1r1p5k29p5k3p8k7p", "7k44p8k1p1r3p1r1p", "1p6k44p8k7p", "1p7k43p8k3p1r3p", "1p7k2p8k21p8k4p6k1p1k7p", "1p19k17p12k2p8k1p1r3p1r1p", "1p8k1p7k1p3k15p3k1p7k1p10k1p1k6p", "1p8k1p7k23p7k3p8k1p1k2p1r3p", "1p8k1p3k1p3k23p3k1p3k3p8k1p1k6p", "1p8k2p5k25p5k4p7k1p2k1r3p1r1p", "1p8k9p1k19p1k9p1k1p7k1p2k6p", "2p7k9r21p9r2p7k1p2k2p1r3p", "2p7k41p7k1p2k6p", "2p7k41p7k1p2k1r3p1r1p", "2p7k41p7k1p2k6p", "2p7k41p7k1p2k2p1r3p", "2p7k40p1r1p9k6p"];
D.forEach((s,y)=>{let x=0;for(const m of s.matchAll(/(\d+)([kpr])/g)){const n=+m[1];k.rect(X+2*x,Y+2*y,X+2*(x+n)-1,Y+2*y+1,C[m[2]],{filled:true});x+=n;}});
// four-point sparkles, paper on the poster's red band
function spark(x,y,c){k.line(x-3,y,x+3,y,c);k.line(x,y-3,x,y+3,c);k.px(x,y,"red");}
spark(28,94,"warm.3");spark(150,92,"warm.3");