int rd(int bank,int index);int wr(int bank,int index,int value);int qmul(int value,int coefficient);int sine(int a);
int fft(int bank,int n,int inverse){
 int i,j,bit,t,size,half,k,angle,co,si,z,re,mi,ar,ai;
 j=0;
 for(i=1;i<n;i++){
  bit=n>>1;while(j&bit){j=j^bit;bit=bit>>1;}j=j^bit;
  if(i<j){t=rd(bank,i);wr(bank,i,rd(bank,j));wr(bank,j,t);t=rd(bank,i+4096);wr(bank,i+4096,rd(bank,j+4096));wr(bank,j+4096,t);}
 }
 for(size=2;size<=n;size=size*2){half=size/2;
  for(k=0;k<half;k++){
   angle=k*(65536/size);co=sine(angle+16384);si=sine(inverse?angle:-angle);
   for(i=k;i<n;i+=size){
    z=i+half;re=qmul(rd(bank,z),co)-qmul(rd(bank,4096+z),si);mi=qmul(rd(bank,z),si)+qmul(rd(bank,4096+z),co);
    ar=rd(bank,i);ai=rd(bank,4096+i);
    if(inverse){wr(bank,i,ar+re);wr(bank,4096+i,ai+mi);wr(bank,z,ar-re);wr(bank,4096+z,ai-mi);}
    else {wr(bank,i,(ar+re)>>1);wr(bank,4096+i,(ai+mi)>>1);wr(bank,z,(ar-re)>>1);wr(bank,4096+z,(ai-mi)>>1);}
   }
  }
 }
 return 0;
}
