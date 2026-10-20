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
int hann(int i,int n){if(n==4096)return sine(i*8);return (32767-sine((i*(65536/n)+16384)&65535))/2;}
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
int magrd(int frameidx,int k){int p;p=(frameidx&7)*1025+k;return rd(2+(p>>14),p&16383);}
int magwr(int frameidx,int k,int v){int p;p=(frameidx&7)*1025+k;wr(2+(p>>14),p&16383,v);return 0;}
int copybank(int sb,int si,int db,int di,int n);
int mask_fft(void);int rotate_fft(int ch);
int fftcache(int f,int ch,int restore);
int cache_fft(int f,int ch,int restore){return fftcache(f,ch,restore);}
int magnitude_bins(int mode,int ch);int peak_list(int threshold);int peak_owner(int count);int export_block(int count,int gain);
int magnitude_frame(int f){
 int ch,k,v,base,count;
 for(ch=0;ch<chans;ch++){
  frame(0,1,ch,f*1024,2048);
  magnitude_bins(0,ch);
  if(cache_fft(f,ch,0)<0)stat=-31;
 }
 base=(f&7)*1025;count=mn(1025,16384-(base&16383));
 copybank(0,7500,2+(base>>14),base&16383,count);
 if(count<1025)copybank(0,7500+count,3,0,1025-count);
 return 0;
}
int fraction15(int a,int b){int r,i;r=0;if(b<=0)return 0;if(a>=b)return 32768;for(i=0;i<15;i++){a=a*2;r=r*2;if(a>=b){a-=b;r++;}}return r;}
int softmask(int h,int p){int v;while(h>16383 || p>16383){h=h>>1;p=p>>1;}h=h*h;p=p*p;v=h+p;return v?fraction15(h,v):0;}
int hpss_mask(int f,int nf){
 int k,j,hi,lo,h,p;
 for(k=0;k<1025;k++){
  for(j=0;j<7;j++){hi=mx(0,mn(nf-1,f+j-3));wr(0,4200+j,magrd(hi,k));}
  for(j=0;j<31;j++){lo=mx(0,mn(1024,k+j-15));wr(0,4240+j,magrd(f,lo));}
  h=median(4200,7);p=median(4240,31);wr(0,9000+k,softmask(h,p));
 }return 0;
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
int resblock(int ch,int out,int offset,int count,int dir);
int flush_block(int ch,int start,int stop,int validstart,int count,int mix);
int clear_norm(int start,int stop);
int residual_frame(int ch,int center,int output){
 int at,q,dir,count,left,offset,start;
 at=center-256;offset=0;
 while(offset<512){
  q=at;dir=1;
  while(q<0||q>=length){if(q<0){q=-q;dir=-dir;}if(q>=length){q=2*(length-1)-q;dir=-dir;}}
  count=dir>0?length-q:q+1;left=512-offset;if(count>left)count=left;
  start=dir>0?q:q-count+1;
  if(load(0,ch,start,count,3584)<0 || load(1,ch,start,count,4096)<0)return -31;
  resblock(ch,output,offset,count,dir);
  at+=count;offset+=count;
 }
 return 0;
}
int flush(int stream,int start,int stop,int half,int len,int mix){
 int outstart,count,ch;
 outstart=mx(0,start-half);count=mx(0,mn(stop-half,len)-outstart);
 for(ch=0;ch<chans;ch++){
  if(mix==1 && count && load(2,ch,outstart,count,4096)<0)stat=-31;
  flush_block(ch,start,stop,outstart+half,count,mix);
  if(count && store(stream,ch,outstart,count,3584)<0)stat=-31;
 }
 clear_norm(start,stop);
 if(stream==1)cached1=-1;if(stream==2)cached2=-1;
 return 0;
}
int harmonic_pass(void){
 int nf,f,generated,need,ch,k,mask,t,tail;
 nf=(length+1023)/1024+1;generated=-1;clear_accum();
 for(f=0;f<nf;f++){
  need=mn(nf-1,f+3);
  while(generated<need){generated++;magnitude_frame(generated);if(poll(f*350/nf)<0)return -22;}
  hpss_mask(f,nf);
  for(ch=0;ch<chans;ch++){
   if(cache_fft(f,ch,1)<0)return -31;
   mask_fft();
   add_fft(1,ch,f*1024,2048);
  }
  for(t=f*1024;t<f*1024+1024;t+=512)flush(1,t,t+512,1024,length,0);
  if(poll(f*350/nf)<0 || stat<0)return stat<0?stat:-22;
 }
 tail=1024+length;
 for(t=nf*1024;t<tail;t+=512)flush(1,t,mn(t+512,tail),1024,length,0);
 invalidate();return 0;
}
int residual_pass(void){
 int nf,f,ch,i,j,t,c,v,w,tail;
 nf=(olen+127)/128+1;pos_reset(128);clear_accum();
 for(f=0;f<nf;f++){
  c=pos_rounded();
  for(ch=0;ch<chans;ch++)if(residual_frame(ch,c,f*128)<0)stat=-31;
  flush(2,f*128,f*128+128,256,olen,0);pos_next();
  if(poll(350+f*150/nf)<0 || stat<0)return stat<0?stat:-22;
 }
 tail=256+olen;
 for(t=nf*128;t<tail;t+=128)flush(2,t,mn(t+128,tail),256,olen,0);
 invalidate();return 0;
}

int transient_detect(int frame);int zero_phase(void);
int update_peaks(int count,int delta,int channels);
int phase_pass(void){
 int nf,f,ch,k,c,prev,delta,guide,pa,dp,inc,mag,magmax,npeak,pk,pk2,own,p,t,r,im,co,si,pr,pi,tail,threshold,reset,hop;
 hop=target>prior?1536:3072;wr(0,26,hop);nf=(olen+hop-1)/hop+1;pos_reset(hop);clear_accum();prev=0;peakout=0;
 zero_phase();
 for(f=0;f<nf;f++){
  c=pos_rounded();delta=c-prev;
  for(ch=0;ch<chans;ch++)frame(0,1+ch,ch,c,4096);
  magmax=magnitude_bins(1,chans);
  reset=transient_detect(f);
  if(f && !reset){
   threshold=magmax/10000;npeak=peak_list(threshold);
   update_peaks(npeak,delta,chans);
   peak_owner(npeak);
  }else zero_phase();
  for(ch=0;ch<chans;ch++){
   copybank(1+ch,0,3,4098+ch*4098,2049);
   copybank(1+ch,4096,3,6147+ch*4098,2049);
   rotate_fft(ch);
  }
  for(ch=0;ch<chans;ch++)add_fft(1+ch,ch,f*hop,4096);
  for(t=f*hop;t<f*hop+hop;t+=512)flush(2,t,mn(t+512,f*hop+hop),2048,olen,2);prev=c;pos_next();
  if(poll(f*900/nf)<0 || stat<0)return stat<0?stat:-22;
 }
 tail=2048+olen;
 for(t=nf*hop;t<tail;t+=512)flush(2,t,mn(t+512,tail),2048,olen,2);
 invalidate();return 0;
}
int export_pass(void){
 int p,ch,i,n,v,gain;
 gain=32768;
 if(peakout>8388352){gain=fraction15(8388096,peakout);}
 for(p=0;p<olen;p+=512){
  n=mn(512,olen-p);
  for(ch=0;ch<chans;ch++){
   if(load(2,ch,p,n,3584)<0)return -31;
   export_block(n,gain);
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
 stat=phase_pass();if(stat<0)return stat;
 return export_pass();
}
