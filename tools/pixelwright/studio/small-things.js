// 1. run_script on "small-things", frame 0: icons, favicons, tags, goods, two slides
const K='outline',P='warm.3',T='plum.2',A='red',B='screen.2',S='plum.3',PT='plum.6',PD='plum.4',TD='plum.5',TK='warm.0',AK='ink.0',AP='pink',BK='screen.1',BP='screen.3';
const C={K,P,T,A,B,S,d:PT,D:PD,a:AK,p:AP,b:BP};
const rows=(x,y,r)=>r.forEach((l,j)=>[...l].forEach((c,i)=>{if(C[c])k.px(x+i,y+j,C[c])}));
let X=0,Y=0;const R=(x,y,w,h,c)=>k.rect(X+x,Y+y,X+x+w-1,Y+y+h-1,c,{filled:true}),BX=(x,y,w,h,c)=>{R(x,y,w,h,K);R(x+1,y+1,w-2,h-2,c)};
const t=p=>p.map(([x,y])=>[x+X,y+Y]),Q=(p,c,l=K)=>{if(c)k.polygon(t(p),c);if(l)k.polygon(t(p),l,{filled:false})},W=(a,b,c,d,e)=>k.line(X+a,Y+b,X+c,Y+d,e),V=(p,c)=>k.curve(t(p),c),E=(a,b,c,d,f,l=K)=>{if(f)k.ellipse(X+a,Y+b,X+c,Y+d,f,{filled:true});if(l)k.ellipse(X+a,Y+b,X+c,Y+d,l,{filled:false})};
const tile=(i,c=K)=>{X=i*18;Y=0;R(1,0,14,16,c);R(0,1,16,14,c)};
const ic=(i,r,c)=>{tile(i,c);rows(X+2,2,r)};
ic(0,['............','............','PPPPPPPPPPPP','PKPPPPPPPPKP','PPKPPPPPPKPP','PPPKPPPPKPPP','PPPPKAAKPPPd','PPPKPAAPKPPd','PPKPPPPPPKdd','PKPPPPPPPdKd','PPPPPPPdddd.']);
ic(1,['.PPPPPPPP...','PPPPPPPPPP..','PPKPKPKPPP..','PPPPPPPPPP..','PPPPPPPPP...','.PP..AAAAAA.','.P..AAAAAAAA','....APPPPPAA','....AAAAAAAA','.....AAAAAA.','.........AA.','..........A.']);
ic(2,['............','.SSSS.......','SSSSSS......','STTTTTTTTT..','ST..........','STPPPPPPPPPP','ST.PPPPPPPPd','SPPAAAPPPPd.','SPPPPPPPPdd.','PPPPPPPddd..','PPPPPPdddd..']);
ic(3,['.PPPPPPPPPP.','.PAAAAAAAAP.','.PPPPPPPPPd.','.PKKPKKPAAd.','.PPPPPPPPPd.','.PKKPKKPKKd.','.PPPPPPPPPd.','.PKKPAAPKKd.','.PPPPPPPPPd.','.PKKPKKPKKd.','.PPPPPPPddd.']);
ic(4,['.....AA..P..','....AAAA.P..','...AAAAAAP..','..AAPPPPAA..','.AAPPPPPPAA.','AAPPPPPPPdAA','..PBBPPKKd..','..PBBPPKKd..','..PPPPPKAd..','..PPPPPKKd..','..PPPPPKKd..']);
ic(5,['............','PPPPPPPPPPPP','PTTTTPBBBBBP','PTPPTPBKKBBP','PKPPKPBKKBBP','PKKKKPKKKKBP','PPPPPPPPPPPP','PAAAAPTTTTTP','PAPPAPTTKTTP','PAPPAPTKKKTP','PKKKKPKKKKKP','PPPPPPPPPPPP']);
ic(6,['...PPPPPP...','..P......P..','.P..AAAA..P.','P..ApAAAA..P','P.ApAAAAAA.P','P.AAAAAAAa.P','P.AAAAAAAa.P','P.AAAAAAaa.P','P..AAAAaa..P','.P..aaaa..P.','..P......P..','...PPPPPP...']);
ic(7,['..PP....Pd..','..PAAAAAAd..','..PP....Pd..','..PP....Pd..','..PPPPPPPd..','..PP....Pd..','..PP....Pd..','..PPPPPPPd..','..PP....Pd..','..PP....Pd..','..PPPPPPPd..','..PP....Pd..']);
ic(8,['............','...KKKKKKKKK','..KPPPPPPPPK','.KPPPPPPPPPK','KPPKKPKKKKPK','KPKKKPPPPPPK','KPPKKPKKKPdK','.KPPPPPPPddK','..KPPPPPdddK','...KKKKKKKKK'],A);
ic(9,['....PPPP..A.','...PPPPPP...','PPPPPPPPPPPP','PPPPKKKKPPPP','PPPKBBBBKPPd','PPPKBbKBKPPd','PPPKBKKBKPPd','PPPKBBBBKPPd','PPPPKKKKPPdd','PPPPPPPPPddd']);
ic(10,['.....AA.....','.....P......','.PPPPPPPPPP.','.PPPPPPPPPd.','PPKKPPPKKPdd','PPKBPPPKBPdd','PPKKPPPKKPdd','.PPPPPPPPPd.','.PAPAPAPAPd.','.PPPPPPPPPd.','..PPPPPPdd..']);
rows(198,0,['................','.......KK.......','......KPPK......','.....KPPPPK.....','....KPPPPPdK....','....KPPPPPdK....','....KPPPPPdK....','....KPPPPPdK....','...KPPPPPPddK...','...KPPPPPPddK...','..KPPPPPPPdddK..','.KKKKKKKKKKKKKK.','......KAAK......','.......KK.......']);
rows(216,0,['............','.....KK.....','....KPK..K..','.KKKPPK...K.','KPPPPPK.K.K.','KPPPPdK..KK.','KPPPPdK..KK.','KPPPddK.K.K.','.KKKPdK...K.','....KPK..K..','.....KK.....']);
rows(230,0,['............','.....KK.....','....KPK.....','.KKKPPK.A..A','KPPPPPK..AA.','KPPPPdK..AA.','KPPPPdK.A..A','KPPPddK.....','.KKKPdK.....','....KPK.....','.....KK.....']);
const hat=(x,c)=>rows(x,0,['..KKKKKK...'+c+'..','..KTSKKK..'+c+c+c+'.','..KTSKKK...'+c+'..','..KTSKKK......','..KTSKKK.'+c+'....','..KKKKKK......','..'+(c=='A'?'AAAAAA':'PPPPPP')+'......','..KKKKKK......','KKKKKKKKKK....','.KKKKKKKK.....']);hat(244,'K');hat(260,'A');
// favicons, 8 px
rows(0,18,['.KKKKKK.','KKKAKKKK','KKKAAKKK','KKKAKAKK','KKKAKKKK','KAAAKKKK','KAAKKKKK','.KKKKKK.']);
rows(10,18,['..KKKK..','.KPPPPK.','KPKPPAPK','KPPKKPPK','KPPKKPPK','KPAPPKPK','.KPPPPK.','..KKKKKK']);
rows(20,18,['...KK...','..KTTK..','...KK...','.KKKKKK.','KPPPPPdK','KAAAAAaK','KpAAAAaK','.KKKKKK.']);
rows(30,18,['KK......','.KKKKKKK','.KAPAPAK','.KPAPAK.','.KAPAPK.','..KKKKK.','..K...K.','.KK..KK.']);
rows(40,18,['KKKKKKKK','KPPPPPPK','.KAAAAK.','.KpAAaK.','.KAAAAKK','.KpAAaK.','KPPPPPPK','KKKKKKKK']);
// tags, muted
rows(50,18,['...K...','..K.K..','..KKK..','.KAPAK.','KAAAAaK','KpAAAaK','KAPPPaK','KAAAAaK','KAAAaaK','KKKKKKK']);
rows(60,18,['...K...','..K.K..','..KKK..','.KPKPK.','KPPPPdK','KPKKKdK','KPPPPdK','KPKKPdK','KPPPddK','KKKKKKK']);
rows(70,18,['...A...','..A.A..','..KKK..','.KPAPK.','KPPPPdK','KPPPPdK','KPPPPdK','KPPPPdK','KPPPddK','KKKKKKK']);
rows(80,18,['...KKK..A','...KPK.A.','...KPKA..','.K.KPA.K.','.K.KAK.K.','.KKAKKKK.','..AKKKK..','.A..K....','A...K....','..KKKKK..']);
// goods, 24 px
const g=i=>{X=i*26;Y=30};
g(0);const bx=(x,y,w,h)=>{Q([[x,y+3],[x+3,y],[x+w,y],[x+w-3,y+3]],P);BX(x,y+3,w-2,h-3,P);Q([[x+w-3,y+3],[x+w,y],[x+w,y+h-4],[x+w-3,y+h-1]],PD);R(x+Math.floor(w/2)-2,y+4,2,h-5,A);R(x+2,y+h-4,3,1,K)};bx(6,0,13,11);bx(0,11,13,13);bx(11,11,13,13);
g(1);for(let i=0;i<4;i++){const y=17-i*5;Q([[1,y+1],[2,y],[21,y],[23,y+1],[23,y+5],[21,y+6],[2,y+6],[1,y+5]],i%2?PT:P);R(17,y+1,5,5,i%2?PD:PT);V([[2,y+4],[8,y+3],[15,y+4]],i%2?PD:K)}R(9,1,3,22,A);R(9,1,1,22,AP);Q([[4,0],[10,2],[5,4]],A);Q([[17,0],[11,2],[16,4]],A);
g(2);Q([[8,3],[15,1],[20,8],[9,11]],T);W(10,4,14,3,S);Q([[9,11],[20,8],[23,16],[10,20]],PD,null);Q([[11,11],[18,9],[20,15],[12,18]],P,null);W(9,11,20,8,A);W(10,3,4,10,K);W(11,3,5,10,K);W(4,10,7,20,K);W(5,10,8,20,K);R(3,9,3,3,A);BX(2,20,12,4,T);R(3,21,9,1,S);
g(3);Q([[1,13],[15,4],[23,9],[9,19]],P);for(let i=0;i<4;i++)for(let j=0;j<3;j++)R(6+i*3+j*2,13-i*2+j*1,1,1,K);Q([[1,13],[9,19],[9,22],[1,16]],T);Q([[9,19],[23,9],[23,12],[9,22]],TD);W(2,17,2,21,K);W(3,18,3,21,K);W(21,14,21,18,K);W(20,15,20,18,K);W(10,18,22,10,A);
g(4);V([[3,13],[4,5],[11,1],[19,5],[20,13]],K);V([[4,13],[5,6],[11,2],[18,6],[19,13]],K);V([[5,11],[6,6],[11,3],[16,5]],S);BX(1,12,7,10,A);R(2,13,1,7,AP);R(6,14,3,6,K);BX(16,12,7,10,A);R(20,13,2,8,AK);R(15,14,3,6,K);V([[4,22],[8,23],[11,22]],K);
g(5);BX(4,1,18,22,P);R(17,2,4,20,PT);BX(1,2,4,2,S);for(let y=3;y<22;y+=4){R(1,y,5,2,K);R(2,y,3,1,P)}R(8,4,9,2,A);for(let y=9;y<19;y+=3)for(let x=8;x<17;x+=3)R(x,y,2,2,(x+y)%5==0?A:K);R(8,20,6,1,K);
// hobbies, small
g(6);Q([[0,6],[6,4],[11,6],[17,4],[23,6],[23,20],[17,18],[11,20],[6,18],[0,20]],P);Q([[12,6],[16,5],[16,17],[12,19]],PD,null);W(11,6,11,20,K);for(let y=8;y<16;y+=3){W(2,y,8,y-1,y==8?A:K);W(15,y-1,20,y,K)}Q([[17,18],[19,18],[19,23],[18,21],[17,23]],A);W(0,21,23,21,K);
g(7);Q([[5,2],[12,1],[13,9],[16,13],[22,15],[23,20],[4,20],[4,14],[6,9]],T);Q([[5,2],[7,2],[7,10],[5,19],[4,19],[4,14],[6,9]],TK,null);for(let i=0;i<4;i++){W(9+(i>2?1:0),4+i*3,13+(i>2?2:0),3+i*3,P)}Q([[3,20],[23,20],[23,22],[13,22],[12,23],[3,23]],A);Q([[5,0],[12,0],[12,2],[5,2]],P);
g(8);BX(8,10,8,4,P);for(const [x,c] of[[0,T],[14,TD]]){Q([[x+2,3],[x+7,3],[x+9,7],[x+9,17],[x+7,21],[x+2,21],[x,17],[x,7]],c);Q([[x+2,3],[x+7,3],[x+6,7],[x,7]],S);R(x+2,11,4,3,A)}
g(9);Q([[3,6],[20,6],[23,17],[0,17]],T);for(let i=0;i<3;i++)R(5+i*3,8,2,2,P);R(15,8,5,2,A);Q([[2,11],[21,11],[22,16],[1,16]],P);for(let i=0;i<6;i++){R(4+i*3,11,1,3,K);R(4+i*3,14,1,2,PD)}R(13,14,3,2,A);R(0,17,24,3,K);R(1,18,22,1,S);R(2,20,2,3,K);R(20,20,2,3,K);V([[19,6],[22,3],[17,1]],K);
g(10);Q([[3,3],[20,3],[23,11],[0,11]],TK);[P,A,B,P,AP].forEach((c,i)=>BX(3+i*4-(i<2?1:0),5,4,6,c));BX(0,11,24,12,P);R(18,12,5,10,PT);BX(6,14,11,4,P);R(8,15,6,1,A);R(9,20,5,2,K);
g(11);BX(5,0,14,24,T);R(6,1,1,21,S);BX(7,3,10,16,P);R(8,4,8,2,K);[[8,14,3,K],[10,11,4,K],[12,8,4,K],[14,8,9,A]].forEach(([x,y,h,c])=>{R(x,y-1,1,h+2,c);R(x,y,2,h,c)});R(10,20,4,2,K);
// slides, 64x40
X=0;Y=58;R(4,1,1,36,K);R(2,36,61,1,K);for(let y=6;y<36;y+=6)for(let x=7;x<62;x+=3)R(x,y,1,1,PD);[[8,7,PT],[19,11,PT],[30,9,PD],[41,17,T],[52,28,A]].forEach(([x,h,c],i)=>{BX(x,36-h,8,h+1,c);R(x+6,37-h,1,h-1,i==4?AK:TD);R(x+2,38,4,1,PD)});V([[7,25],[17,21],[27,23],[38,14],[56,3]],A);V([[7,26],[17,22],[27,24],[38,15],[56,4]],A);Q([[54,0],[61,0],[60,7]],A,null);R(1,3,2,1,K);R(1,18,2,1,K);
X=66;const bb=(x,y,c)=>{R(x+1,y+1,18,11,PD);BX(x,y,18,11,P);R(x+1,y+1,16,2,c);R(x+3,y+5,10,1,K);R(x+3,y+7,7,1,PD)};bb(0,2,T);bb(44,2,B);bb(22,27,A);W(20,7,40,7,K);W(20,8,40,8,K);Q([[38,4],[43,7],[38,11]],K,null);W(53,15,43,28,K);W(54,15,44,28,K);Q([[41,25],[41,31],[47,29]],K,null);W(20,30,9,18,A);W(21,30,10,18,A);Q([[6,20],[8,14],[13,18]],A,null);for(let y=11;y<25;y+=3)R(31,y,1,2,A);

// 2. run_script on "small-things", frame 0: ClipTok: a clapperboard instead of a note
const C={K:'outline',P:'warm.3',A:'red',a:'ink.0',d:'plum.6'};k.rect(0,18,7,25,'transparent',{filled:true});['.....KKK','.KKKKPPK','KPPKKPKK','KKKKKKKK','KAAPAAaK','KAAPPAaK','KAAPAAaK','KKKKKKKK'].forEach((l,j)=>[...l].forEach((c,i)=>{if(C[c])k.px(i,18+j,C[c])}));

