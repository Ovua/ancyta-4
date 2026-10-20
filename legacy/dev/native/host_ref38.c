#include <stdint.h>
#include <stdlib.h>
#include <stdio.h>
#include <math.h>
#include <string.h>
#include "tables.h"
static int32_t mem[5][16384];
static int32_t *streams[5];static int cfgv[16];static int stage=-1;
int rd(int b,int i){if(b<0||b>4||i<0||i>=16384){fprintf(stderr,"read %d %d\n",b,i);abort();}return mem[b][i];}
int wr(int b,int i,int v){if(b<0||b>4||i<0||i>=16384){fprintf(stderr,"write %d %d\n",b,i);abort();}mem[b][i]=v;return 0;}
int cfg(int i){return cfgv[i];}
int qmul(int a,int b){return (int)(((int64_t)a*b)/32768);}
int norm(int a,int b){int sign=a<0;uint32_t v=sign?-(uint32_t)a:(uint32_t)a;while(b>65535){b>>=1;v>>=1;}if(!b)abort();int r=(int)(((uint64_t)v<<15)/b);return sign?-r:r;}
int sine(int a){unsigned t=(unsigned)a&65535,q=t>>14,i=t&16383; if(q&1)i=16384-i;unsigned p=i>>4,f=i&15;int v=sintab[p];if(f)v+=(sintab[p+1]-v)*f/16;return q>=2?-v:v;}
int phase(int r,int im){int sr=r<0,sy=im<0;unsigned a=sr?-(unsigned)r:r,b=sy?-(unsigned)im:im;while(a>32767||b>32767){a>>=1;b>>=1;}if(!a&&!b)return 0;unsigned lo=a<b?a:b,hi=a>b?a:b;unsigned sc=lo*1024,ix=sc/hi,rem=sc%hi;int z=atantab[ix];if(ix<1024)z+=(atantab[ix+1]-z)*rem/hi;if(b>a)z=4194304-z;if(sr)z=8388608-z;if(sy)z=-z;z&=16777215;return z>=8388608?z-16777216:z;}
int hypotq(int aa,int bb){uint32_t a=aa<0?-(uint32_t)aa:aa,b=bb<0?-(uint32_t)bb:bb;int shift=0;while(a>16383||b>16383){a>>=1;b>>=1;shift++;}uint32_t v=a*a+b*b;uint32_t root=(uint32_t)sqrt((double)v);while((uint64_t)root*root>v)root--;while((uint64_t)(root+1)*(root+1)<=v)root++;return (int)(root<<shift);}
int median(int index,int n){int32_t *p=&mem[0][index];for(int j=1;j<n;j++){int v=p[j],i=j;while(i>0&&p[i-1]>v){p[i]=p[i-1];i--;}p[i]=v;}return p[n/2];}

static int rq(int a,int b){return (int)(((int64_t)a*b+16384)>>15);}
static void bfcomplex(int bank,int n,int inverse){
 int16_t t[4096][2]; int e=0,lg=0;uint32_t peak=0;
 for(int i=0;i<n;i++)for(int c=0;c<2;c++){int32_t v=mem[bank][i+c*4096];uint32_t a=v<0?-(uint32_t)v:v;if(a>peak)peak=a;}
 while(peak>6143){peak>>=1;e++;}
 for(int i=0;i<n;i++)for(int c=0;c<2;c++)t[i][c]=mem[bank][i+c*4096]>>e;
 for(int i=1,j=0;i<n;i++){int bit=n>>1;while(j&bit){j^=bit;bit>>=1;}j^=bit;if(i<j)for(int c=0;c<2;c++){int v=t[i][c];t[i][c]=t[j][c];t[j][c]=v;}}
 for(int i=n;i>1;i>>=1)lg++;
 int m=1;
 if(lg&1){peak=0;for(int i=0;i<n;i+=2)for(int c=0;c<2;c++){int a=t[i][c],b=t[i+1][c];t[i][c]=a+b;t[i+1][c]=a-b;peak|=a+b<0?~(a+b):a+b;peak|=a-b<0?~(a-b):a-b;}m=2;}
 for(;4*m<=n;m*=4){
  int sh=0;while(peak>6143){peak>>=1;sh++;}e+=sh;
  if(sh)for(int i=0;i<n;i++)for(int c=0;c<2;c++)t[i][c]>>=sh;
  peak=0;
  for(int j=0;j<m;j++){
   int co[3],si[3],ha[3];int muls[]={2,1,3};
   for(int r=0;r<3;r++){int ph=j*muls[r]*(65536/(4*m));co[r]=sine(ph+16384);si[r]=sine(ph)*(inverse?1:-1);ha[r]=(co[r]+si[r])>>1;}
   for(int i=j;i<n;i+=4*m){
    int v[3][2];
    for(int r=0;r<3;r++){int a=t[i+(r+1)*m][0],b=t[i+(r+1)*m][1];
     if(si[r]==0){v[r][0]=a;v[r][1]=b;}
     else if(co[r]==0){v[r][0]=si[r]>0?-b:b;v[r][1]=si[r]>0?a:-a;}
     else {int k1=rq(a,co[r]),k2=rq(b,si[r]);v[r][0]=k1-k2;v[r][1]=(int)(((int64_t)(a+b)*ha[r]+8192)>>14)-k1-k2;}
    }
    int qr=t[i][0]+v[0][0],qi=t[i][1]+v[0][1];
    int rr=t[i][0]-v[0][0],ri=t[i][1]-v[0][1];
    int sr=v[1][0]+v[2][0],ss=v[1][1]+v[2][1];
    int tr=v[1][0]-v[2][0],ti=v[1][1]-v[2][1];if(inverse){tr=-tr;ti=-ti;}
    int y[4][2]={{qr+sr,qi+ss},{rr+ti,ri-tr},{qr-sr,qi-ss},{rr-ti,ri+tr}};
    for(int r=0;r<4;r++)for(int c=0;c<2;c++){int z=y[r][c];if(z< -32768||z>32767){fprintf(stderr,"FFT overflow\n");abort();}t[i+r*m][c]=z;peak|=z<0?~z:z;}
   }
  }
 }
 int sh=e-(inverse?0:lg);
 for(int i=0;i<n;i++)for(int c=0;c<2;c++)mem[bank][i+c*4096]=sh>=0?(int32_t)t[i][c]*(1<<sh):((int)t[i][c]>>-sh);
}
int fft(int bank,int n,int inverse){
 int m=n/2;int32_t *r=mem[bank],*im=mem[bank]+4096;
 if(!inverse){for(int i=0;i<m;i++){int a=r[2*i],b=r[2*i+1];r[i]=a;im[i]=b;}bfcomplex(bank,m,0);}
 int ar=r[0],bi=inverse?r[m]:im[0];r[0]=(ar+bi)>>1;
 if(inverse)im[0]=(ar-bi)>>1;else {r[m]=(ar-bi)>>1;im[0]=im[m]=0;}
 for(int k=1;k<=m/2;k++){
  int q=m-k;int er=(r[k]+r[q])>>1,ei=(im[k]-im[q])>>1,orr=(r[k]-r[q])>>1,oi=(im[k]+im[q])>>1;
  int co=sine(k*(65536/n)+16384),si=sine(k*(65536/n));
  int tr=(inverse?-qmul(oi,co):qmul(oi,co))-qmul(orr,si);
  int ti=(inverse?qmul(orr,co):-qmul(orr,co))-qmul(oi,si);
  r[k]=er+tr;im[k]=ei+ti;r[q]=er-tr;im[q]=ti-ei;
  if(!inverse){r[k]>>=1;im[k]>>=1;if(q!=k){r[q]>>=1;im[q]>>=1;}}
 }
 if(!inverse){for(int i=1;i<m;i++){r[n-i]=r[i];im[n-i]=-im[i];}}
 else{bfcomplex(bank,m,1);for(int i=m-1;i>=0;i--){r[2*i]=r[i]*2;r[2*i+1]=im[i]*2;}}
 return 0;
}
int load(int s,int ch,int start,int count,int index){int n=s==4?65536:(s<2?cfgv[0]:cfgv[1]);if(s<0||s==3||s>4||ch<0||ch>=cfgv[2]||start<0||start+count>n||count<0||count>512)abort();memcpy(&mem[0][index],streams[s]+ch*n+start,count*4);return 0;}
int store(int s,int ch,int start,int count,int index){int n=s==4?65536:(s==1?cfgv[0]:cfgv[1]);if(s<1||s>4||ch<0||ch>=cfgv[2]||start<0||start+count>n||count<0||count>512)abort();memcpy(streams[s]+ch*n+start,&mem[0][index],count*4);return 0;}
int poll(int p){if(p/100!=stage){stage=p/100;fprintf(stderr,"%d%%\n",p/10);}return 0;}
int run(void);
int main(int argc,char **argv){if(argc<7)return 2;FILE*f=fopen(argv[1],"rb");if(!f)return 3;int n=atoi(argv[3]),ch=atoi(argv[4]),pr=atoi(argv[5]),tar=atoi(argv[6]);cfgv[0]=n;cfgv[1]=(int)((int64_t)n*pr/tar);cfgv[2]=ch;cfgv[3]=pr;cfgv[4]=tar;for(int s=0;s<5;s++)streams[s]=calloc((s==4?65536:(s<2?n:cfgv[1]))*ch,4);for(int i=0;i<n*ch;i++){int16_t v;if(fread(&v,2,1,f)!=1)return 4;streams[0][i]=(int)v*256;}fclose(f);int r=run();fprintf(stderr,"result=%d gain=%d peakQ8=%d frames=%d\n",r,mem[0][80],mem[0][81],cfgv[1]);if(r)return 5;f=fopen(argv[2],"wb");for(int i=0;i<cfgv[1]*ch;i++){int16_t v=streams[3][i];fwrite(&v,2,1,f);}fclose(f);
 if(argc>7){for(int s=1;s<3;s++){char p[1024];snprintf(p,sizeof(p),"%s_stream%d.pcm32",argv[7],s);f=fopen(p,"wb");fwrite(streams[s],4,(s<2?n:cfgv[1])*ch,f);fclose(f);}}
 return 0;}
int copybank(int sb,int si,int db,int di,int n){memmove(mem[db]+di,mem[sb]+si,n*4);return 0;}
int mask_fft(void){for(int k=0;k<2048;k++){int mask=mem[0][9000+(k<=1024?k:2048-k)];mem[1][k]=qmul(mem[1][k],mask);mem[1][k+4096]=qmul(mem[1][k+4096],mask);}return 0;}
int rotate_fft(int ch){int b=1+ch;for(int k=0;k<=2048;k++){int ph=mem[3][k]>>8,co=sine(ph+16384),si=sine(ph);int r=mem[b][k],im=mem[b][k+4096];int nr=qmul(r,co)-qmul(im,si),ni=qmul(r,si)+qmul(im,co);mem[b][k]=nr;mem[b][k+4096]=ni;if(k>0&&k<2048){mem[b][4096-k]=nr;mem[b][8192-k]=-ni;}}return 0;}
int resblock(int ch,int out,int offset,int count,int dir){for(int i=0;i<count;i++){int pos=dir>0?i:count-1-i;int v=mem[0][3584+pos]-mem[0][4096+pos],w=(32767-sine(((offset+i)*128+16384)&65535))/2;int j=(out+offset+i)&4095;mem[4][ch*4096+j]+=qmul(v,w);if(ch==0)mem[4][8192+j]+=w;}return 0;}
extern int peakout;
int flush_block(int ch,int start,int stop,int validstart,int count,int mix){int idx=0;for(int t=start;t<stop;t++){int j=t&4095;if(t>=validstart&&idx<count){int v=norm(mem[4][ch*4096+j],mem[4][8192+j]);if(mix){if(mix==1)v+=mem[0][4096+idx];if(abs(v)>peakout)peakout=abs(v);}mem[0][3584+idx++]=v;}mem[4][ch*4096+j]=0;}return 0;}
int clear_norm(int start,int stop){for(int t=start;t<stop;t++)mem[4][8192+(t&4095)]=0;return 0;}

int magnitude_bins(int mode,int ch){int max=0,n=mode?2049:1025;for(int k=0;k<n;k++){int a=hypotq(mem[1][k],mem[1][4096+k]);if(!mode){if(ch)a=hypotq(mem[0][7500+k],a);mem[0][7500+k]=a;}else{if(ch==2)a=hypotq(a,hypotq(mem[2][k],mem[2][4096+k]));mem[3][12294+k]=a;if(a>max)max=a;}}return max;}
int peak_list(int threshold){int maxk=1,np=0;for(int k=1;k<2048;k++){int mag=mem[3][12294+k];if(mag>mem[3][12294+maxk])maxk=k;if(mag>threshold&&mag>0&&mag>=mem[3][12294+(k>1?k-2:0)]&&mag>=mem[3][12294+k-1]&&mag>=mem[3][12294+k+1]&&mag>=mem[3][12294+(k+2<2049?k+2:2048)])mem[0][5120+np++]=k;}if(!np){mem[0][5120]=maxk;np=1;}return np;}
int peak_owner(int count){int own=0,pk=mem[0][5120],pk2=count>1?mem[0][5121]:10000;for(int k=0;k<2049;k++){while(own+1<count&&k*2>pk+pk2){own++;pk=pk2;pk2=own+1<count?mem[0][5121+own]:10000;}mem[3][k]=mem[3][2049+pk];}mem[3][0]=mem[3][2048]=0;return 0;}
int export_block(int n,int gain){for(int i=0;i<n;i++){int v=qmul(mem[0][3584+i],gain);v=v<0?-((-v+128)/256):(v+128)/256;v=v< -32768?-32768:(v>32767?32767:v);mem[0][3584+i]=v;}return 0;}
int fftcache(int f,int ch,int restore){int a=((f&3)+4*ch)*2048;if(!restore){memcpy(mem[3]+a,mem[1],4096);memcpy(mem[3]+a+1024,mem[1]+4096,4096);mem[3][a+1024]=mem[1][1024];}else{memcpy(mem[1],mem[3]+a,4096);memcpy(mem[1]+4096,mem[3]+a+1024,4096);mem[1][1024]=mem[1][4096];mem[1][4096]=mem[1][5120]=0;for(int k=1;k<1024;k++){mem[1][2048-k]=mem[1][k];mem[1][6144-k]=-mem[1][4096+k];}}return 0;}

int transient_detect(int f){unsigned total=0,pos=0;for(int k=0;k<2049;k++){int a=mem[3][12294+k],old=mem[2][8192+k];total+=a;if(a>old)pos+=a-old;mem[2][8192+k]=a;}unsigned prior=mem[0][0x5c/4];int reset=pos>total/2&&total>prior+prior/4&&f-mem[0][0x60/4]>=2;mem[0][0x5c/4]=total;if(reset){mem[0][0x60/4]=f;mem[0][0x64/4]++;}return reset;}
int zero_phase(void){memset(mem[3],0,2049*4);return 0;}

int update_peaks(int count,int delta,int channels){for(int p=0;p<count;p++){int k=mem[0][5120+p],guide=0,r=mem[1][k],im=mem[1][4096+k];if(channels==2){int pr=mem[2][k],pi=mem[2][4096+k];if(hypotq(pr,pi)>hypotq(r,im)){guide=1;r=pr;im=pi;}}int pa=phase(r,im);int dp=(pa-phase(mem[3][4098+guide*4098+k],mem[3][6147+guide*4098+k])-k*4096*delta)&16777215;if(dp>=8388608)dp-=16777216;int inc=k*4096*(mem[0][26]-delta)+(dp/delta)*(mem[0][26]-delta)+(dp%delta)*(mem[0][26]-delta)/delta;int z=(mem[3][k]+inc)&16777215;mem[3][2049+k]=z>=8388608?z-16777216:z;}return 0;}
