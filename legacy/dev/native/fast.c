int frame(int stream,int bank,int ch,int center,int n); int clear_accum(void); int add_fft(int bank,int ch,int center,int n);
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

int mirror(int p,int n){while(p<0 || p>=n){if(p<0)p=-p;if(p>=n)p=2*(n-1)-p;}return p;}
int pos_reset(int hop){inputpos=0;iprem=0;lastipos=0;stepbase=hop*target/prior;steprem=hop*target%prior;return 0;}
int pos_next(void){lastipos=inputpos;inputpos+=stepbase;iprem+=steprem;if(iprem>=prior){inputpos++;iprem-=prior;}return 0;}
int pos_rounded(void){int z;z=inputpos;if(iprem*2>prior || (iprem*2==prior && (z&1)))z++;return z;}
int invalidate(void){cached0=-1;cached1=-1;cached2=-1;cachech0=-1;cachech1=-1;cachech2=-1;return 0;}

int copybank(int sb,int si,int db,int di,int n);
int mask_fft(void);int rotate_fft(int ch);
int fftcache(int f,int ch,int restore);

int magnitude_bins(int mode,int ch);int peak_list(int threshold);int peak_owner(int count);int export_block(int count,int gain);

int fraction15(int a,int b){int r,i;r=0;if(b<=0)return 0;if(a>=b)return 32768;for(i=0;i<15;i++){a=a*2;r=r*2;if(a>=b){a-=b;r++;}}return r;}

int resblock(int ch,int out,int offset,int count,int dir);
int flush_block(int ch,int start,int stop,int validstart,int count,int mix);
int clear_norm(int start,int stop);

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
