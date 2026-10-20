int rd(int bank,int index); int wr(int bank,int index,int value);
int qmul(int value,int coefficient); int norm(int value,int denominator);
int sine(int angle); int phase(int re,int im); int hypotq(int a,int b);
int median(int index,int count); int fft(int bank,int size,int inverse);
int load(int stream,int channel,int start,int count,int index);
int store(int stream,int channel,int start,int count,int index);
int poll(int progress); int cfg(int index);
int length,olen,chans,prior,target;
int cached0,cached1,cached2,cachech0,cachech1,cachech2;
int inputpos,iprem,lastipos,stepbase,steprem,peakout,stat;

int ab(int a){return a<0?-a:a;}
int mn(int a,int b){return a<b?a:b;}
int mx(int a,int b){return a>b?a:b;}
int wrap(int a){a=a&16777215;return a>=8388608?a-16777216:a;}
int hann(int i,int n){return (32767-sine((i*(65536/n)+16384)&65535))/2;}
int mirror(int p,int n){while(p<0 || p>=n){if(p<0)p=-p;if(p>=n)p=2*(n-1)-p;}return p;}
int pos_reset(int hop){inputpos=0;iprem=0;lastipos=0;stepbase=hop*target/prior;steprem=hop*target%prior;return 0;}
int pos_next(void){lastipos=inputpos;inputpos+=stepbase;iprem+=steprem;if(iprem>=prior){inputpos++;iprem-=prior;}return 0;}
int pos_rounded(void){int z;z=inputpos;if(iprem*2>prior || (iprem*2==prior && (z&1)))z++;return z;}
int invalidate(void){cached0=-1;cached1=-1;cached2=-1;cachech0=-1;cachech1=-1;cachech2=-1;return 0;}
int sample(int stream,int ch,int p){
 int len,cpos,cchan,index,begin,count;
 len=stream==2?olen:length;p=mirror(p,len);
 cpos=stream==0?cached0:(stream==1?cached1:cached2);
 cchan=stream==0?cachech0:(stream==1?cachech1:cachech2);
 index=2048+stream*512;
 if(cchan!=ch || cpos<0 || p<cpos || p>=cpos+512){
  begin=(p/512)*512;count=mn(512,len-begin);
  if(load(stream,ch,begin,count,index)<0)stat=-31;
  cpos=begin;
  if(stream==0){cached0=begin;cachech0=ch;}
  if(stream==1){cached1=begin;cachech1=ch;}
  if(stream==2){cached2=begin;cachech2=ch;}
 }
 return rd(0,index+p-cpos);
}
int frame(int stream,int bank,int ch,int center,int n){
 int i;
 for(i=0;i<n;i++){wr(bank,i,qmul(sample(stream,ch,center-n/2+i),hann(i,n)));wr(bank,4096+i,0);}
 fft(bank,n,0);return 0;
}
int magrd(int frameidx,int k){int p;p=(frameidx%31)*1025+k;return rd(2+(p>>14),p&16383);}
int magwr(int frameidx,int k,int v){int p;p=(frameidx%31)*1025+k;wr(2+(p>>14),p&16383,v);return 0;}
int copybank(int sb,int si,int db,int di,int n);
int mask_fft(void);int rotate_fft(int ch);
int cache_fft(int f,int ch,int restore){
 int i,addr;
 addr=(f&15)*4096;
 for(i=0;i<2048;i+=512){
  if(restore){
   if(load(4,ch,addr+i,512,3584)<0)return -31;
   copybank(0,3584,1,i,512);
   if(load(4,ch,addr+2048+i,512,3584)<0)return -31;
   copybank(0,3584,1,4096+i,512);
  }else{
   copybank(1,i,0,3584,512);
   if(store(4,ch,addr+i,512,3584)<0)return -31;
   copybank(1,4096+i,0,3584,512);
   if(store(4,ch,addr+2048+i,512,3584)<0)return -31;
  }
 }
 return 0;
}
int magnitude_frame(int f){
 int ch,k,v,base,count;
 for(ch=0;ch<chans;ch++){
  frame(0,1,ch,f*256,2048);
  for(k=0;k<1025;k++){
   v=hypotq(rd(1,k),rd(1,k+4096));
   if(ch)v=hypotq(rd(0,7500+k),v);
   wr(0,7500+k,v);
  }
  if(cache_fft(f,ch,0)<0)stat=-31;
 }
 base=(f%31)*1025;count=mn(1025,16384-(base&16383));
 copybank(0,7500,2+(base>>14),base&16383,count);
 if(count<1025)copybank(0,7500+count,3,0,1025-count);
 return 0;
}
int fraction15(int a,int b){int r,i;r=0;if(b<=0)return 0;if(a>=b)return 32768;for(i=0;i<15;i++){a=a*2;r=r*2;if(a>=b){a-=b;r++;}}return r;}
int softmask(int h,int p){int v;while(h>16383 || p>16383){h=h>>1;p=p>>1;}h=h*h;p=p*p;v=h+p;return v?fraction15(h,v):0;}
int hpss_mask(int f,int nf){
 int k,j,hi,lo,h,p;
 for(k=0;k<1025;k++){
  for(j=0;j<31;j++){
   hi=mx(0,mn(nf-1,f+j-15));lo=mx(0,mn(1024,k+j-15));
   wr(0,4200+j,magrd(hi,k));wr(0,4240+j,magrd(f,lo));
  }
  h=median(4200,31);p=median(4240,31);
  wr(0,9000+k,softmask(h,p));
 }
 return 0;
}
int clear_accum(void){int i;for(i=0;i<12288;i++)wr(4,i,0);return 0;}
int add_fft(int bank,int ch,int center,int n){
 int i,j,v,w;
 fft(bank,n,1);
 for(i=0;i<n;i++){
  j=(center+i)&4095;w=hann(i,n);v=qmul(rd(bank,i),w);
  wr(4,ch*4096+j,rd(4,ch*4096+j)+v);
  if(ch==0)wr(4,8192+j,rd(4,8192+j)+qmul(w,w));
 }
 return 0;
}
int flush(int stream,int start,int stop,int half,int len,int mix){
 int t,ch,p,j,v,n,outstart,count;
 outstart=mx(0,start-half);count=mx(0,mn(stop-half,len)-outstart);
 for(ch=0;ch<chans;ch++){
  for(t=start;t<stop;t++){
   j=t&4095;p=t-half;
   if(p>=0 && p<len){
    n=rd(4,8192+j);v=norm(rd(4,ch*4096+j),n);
    if(mix){v+=sample(2,ch,p);peakout=mx(peakout,ab(v));}
    wr(0,3584+p-outstart,v);
   }
   wr(4,ch*4096+j,0);
  }
  if(count && store(stream,ch,outstart,count,3584)<0)stat=-31;
 }
 for(t=start;t<stop;t++)wr(4,8192+(t&4095),0);
 if(stream==1)cached1=-1;
 if(stream==2)cached2=-1;
 return 0;
}
int harmonic_pass(void){
 int nf,f,generated,need,ch,k,mask,t,tail;
 nf=(length+255)/256+1;generated=-1;clear_accum();
 for(f=0;f<nf;f++){
  need=mn(nf-1,f+15);
  while(generated<need){generated++;magnitude_frame(generated);if(poll(f*350/nf)<0)return -22;}
  hpss_mask(f,nf);
  for(ch=0;ch<chans;ch++){
   if(cache_fft(f,ch,1)<0)return -31;
   mask_fft();
   add_fft(1,ch,f*256,2048);
  }
  flush(1,f*256,f*256+256,1024,length,0);
  if(poll(f*350/nf)<0 || stat<0)return stat<0?stat:-22;
 }
 tail=1024+length;
 for(t=nf*256;t<tail;t+=256)flush(1,t,mn(t+256,tail),1024,length,0);
 invalidate();return 0;
}
int residual_pass(void){
 int nf,f,ch,i,j,t,c,v,w,tail;
 nf=(olen+127)/128+1;pos_reset(128);clear_accum();
 for(f=0;f<nf;f++){
  c=pos_rounded();
  for(ch=0;ch<chans;ch++){
   for(i=0;i<512;i++){
    j=(f*128+i)&4095;w=hann(i,512);
    v=sample(0,ch,c-256+i)-sample(1,ch,c-256+i);
    wr(4,ch*4096+j,rd(4,ch*4096+j)+qmul(v,w));
    if(ch==0)wr(4,8192+j,rd(4,8192+j)+w);
   }
  }
  flush(2,f*128,f*128+128,256,olen,0);pos_next();
  if(poll(350+f*150/nf)<0 || stat<0)return stat<0?stat:-22;
 }
 tail=256+olen;
 for(t=nf*128;t<tail;t+=128)flush(2,t,mn(t+128,tail),256,olen,0);
 invalidate();return 0;
}

int phase_pass(void){
 int nf,f,ch,k,c,prev,delta,guide,pa,dp,inc,mag,magmax,npeak,pk,pk2,own,p,t,r,im,co,si,pr,pi,tail,threshold;
 nf=(olen+511)/512+1;pos_reset(512);clear_accum();prev=0;peakout=0;
 for(k=0;k<2049;k++)wr(3,k,0);
 for(f=0;f<nf;f++){
  c=pos_rounded();delta=c-prev;
  for(ch=0;ch<chans;ch++)frame(1,1+ch,ch,c,4096);
  magmax=0;
  for(k=0;k<2049;k++){
   mag=hypotq(rd(1,k),rd(1,4096+k));
   if(chans==2)mag=hypotq(mag,hypotq(rd(2,k),rd(2,4096+k)));
   wr(3,12294+k,mag);magmax=mx(magmax,mag);
  }
  if(f){
   threshold=magmax/10000;npeak=0;pk=1;
   for(k=1;k<2048;k++){
    mag=rd(3,12294+k);
    if(mag>rd(3,12294+pk))pk=k;
    if(mag>threshold && mag>0 && mag>=rd(3,12294+mx(0,k-2)) && mag>=rd(3,12294+k-1) && mag>=rd(3,12294+k+1) && mag>=rd(3,12294+mn(2048,k+2))){wr(0,5120+npeak,k);npeak++;}
   }
   if(npeak==0){wr(0,5120,pk);npeak=1;}
   for(p=0;p<npeak;p++){
    k=rd(0,5120+p);guide=0;r=rd(1,k);im=rd(1,4096+k);
    if(chans==2){
     pr=rd(2,k);pi=rd(2,4096+k);
     if(hypotq(pr,pi)>hypotq(r,im)){guide=1;r=pr;im=pi;}
    }
    pa=phase(r,im);
    dp=wrap(pa-phase(rd(3,4098+guide*4098+k),rd(3,6147+guide*4098+k))-k*4096*delta);
    inc=k*4096*(512-delta)+(dp/delta)*(512-delta)+(dp%delta)*(512-delta)/delta;
    wr(3,2049+k,wrap(rd(3,k)+inc));
   }
   own=0;pk=rd(0,5120);pk2=npeak>1?rd(0,5121):10000;
   for(k=0;k<2049;k++){
    while(own+1<npeak && k*2>pk+pk2){own++;pk=pk2;pk2=own+1<npeak?rd(0,5121+own):10000;}
    wr(3,k,rd(3,2049+pk));
   }
   wr(3,0,0);wr(3,2048,0);
  }
  for(ch=0;ch<chans;ch++){
   copybank(1+ch,0,3,4098+ch*4098,2049);
   copybank(1+ch,4096,3,6147+ch*4098,2049);
   rotate_fft(ch);
  }
  for(ch=0;ch<chans;ch++)add_fft(1+ch,ch,f*512,4096);
  flush(2,f*512,f*512+512,2048,olen,1);prev=c;pos_next();
  if(poll(500+f*400/nf)<0 || stat<0)return stat<0?stat:-22;
 }
 tail=2048+olen;
 for(t=nf*512;t<tail;t+=512)flush(2,t,mn(t+512,tail),2048,olen,1);
 invalidate();return 0;
}
int export_pass(void){
 int p,ch,i,n,v,gain;
 gain=32768;
 if(peakout>8388352){gain=fraction15(8388096,peakout);}
 for(p=0;p<olen;p+=512){
  n=mn(512,olen-p);
  for(ch=0;ch<chans;ch++){
   for(i=0;i<n;i++){
    v=qmul(sample(2,ch,p+i),gain);v=v<0?-((-v+128)/256):(v+128)/256;
    v=mx(-32768,mn(32767,v));wr(0,3584+i,v);
   }
   if(store(3,ch,p,n,3584)<0)return -31;
  }
  if(poll(900+p*100/olen)<0 || stat<0)return stat<0?stat:-22;
 }
 wr(0,80,gain);wr(0,81,peakout);return 0;
}
int identity(void){int p,ch,i,n,v;for(p=0;p<length;p+=512){n=mn(512,length-p);for(ch=0;ch<chans;ch++){load(0,ch,p,n,3584);for(i=0;i<n;i++)wr(0,3584+i,rd(0,3584+i)/256);store(3,ch,p,n,3584);}if(poll(p*1000/length)<0)return -22;}return 0;}
int run(void){
 length=cfg(0);olen=cfg(1);chans=cfg(2);prior=cfg(3);target=cfg(4);stat=0;invalidate();
 if(length<32 || olen<32 || chans<1 || chans>2 || prior<=0 || target<=0 || target*2<prior || target>prior*2)return -9;
 if(prior==target)return identity();
 stat=harmonic_pass();if(stat<0)return stat;
 stat=residual_pass();if(stat<0)return stat;
 stat=phase_pass();if(stat<0)return stat;
 return export_pass();
}
