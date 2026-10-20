#include <stdint.h>
#include <stdlib.h>
#include <stdio.h>
#include <math.h>
#include <string.h>
#include "tables.h"
static int32_t mem[5][16384];
static int32_t *streams[4];static int cfgv[16];static int stage=-1;
int rd(int b,int i){if(b<0||b>4||i<0||i>=16384){fprintf(stderr,"read %d %d\n",b,i);abort();}return mem[b][i];}
int wr(int b,int i,int v){if(b<0||b>4||i<0||i>=16384){fprintf(stderr,"write %d %d\n",b,i);abort();}mem[b][i]=v;return 0;}
int cfg(int i){return cfgv[i];}
int qmul(int a,int b){return (int)(((int64_t)a*b)/32768);}
int norm(int a,int b){int sign=a<0;uint32_t v=sign?-(uint32_t)a:(uint32_t)a;while(b>65535){b>>=1;v>>=1;}if(!b)abort();int r=(int)(((uint64_t)v<<15)/b);return sign?-r:r;}
int sine(int a){unsigned t=(unsigned)a&65535,q=t>>14,i=t&16383; if(q&1)i=16384-i;unsigned p=i>>4,f=i&15;int v=sintab[p];if(f)v+=(sintab[p+1]-v)*f/16;return q>=2?-v:v;}
int phase(int r,int im){int sr=r<0,sy=im<0;unsigned a=sr?-(unsigned)r:r,b=sy?-(unsigned)im:im;while(a>32767||b>32767){a>>=1;b>>=1;}if(!a&&!b)return 0;unsigned lo=a<b?a:b,hi=a>b?a:b;unsigned sc=lo*1024,ix=sc/hi,rem=sc%hi;int z=atantab[ix];if(ix<1024)z+=(atantab[ix+1]-z)*rem/hi;if(b>a)z=4194304-z;if(sr)z=8388608-z;if(sy)z=-z;z&=16777215;return z>=8388608?z-16777216:z;}
int hypotq(int aa,int bb){uint32_t a=aa<0?-(uint32_t)aa:aa,b=bb<0?-(uint32_t)bb:bb;int shift=0;while(a>16383||b>16383){a>>=1;b>>=1;shift++;}uint32_t v=a*a+b*b;uint32_t root=(uint32_t)sqrt((double)v);while((uint64_t)root*root>v)root--;while((uint64_t)(root+1)*(root+1)<=v)root++;return (int)(root<<shift);}
int median(int index,int n){int32_t *p=&mem[0][index];for(int j=1;j<n;j++){int v=p[j],i=j;while(i>0&&p[i-1]>v){p[i]=p[i-1];i--;}p[i]=v;}return p[n/2];}
int fft(int bank,int n,int inverse){
 int32_t *r=mem[bank],*im=mem[bank]+4096;int j=0;
 for(int i=1;i<n;i++){int bit=n>>1;while(j&bit){j^=bit;bit>>=1;}j^=bit;if(i<j){int t=r[i];r[i]=r[j];r[j]=t;t=im[i];im[i]=im[j];im[j]=t;}}
 for(int size=2;size<=n;size*=2){int half=size/2;for(int k=0;k<half;k++){
  int angle=k*(65536/size),co=sine(angle+16384),si=sine(inverse?angle:-angle);
  for(int i=k;i<n;i+=size){int z=i+half;int re=qmul(r[z],co)-qmul(im[z],si);int mi=qmul(r[z],si)+qmul(im[z],co);int ar=r[i],ai=im[i];r[i]=ar+re;im[i]=ai+mi;r[z]=ar-re;im[z]=ai-mi;if(!inverse){r[i]>>=1;im[i]>>=1;r[z]>>=1;im[z]>>=1;}}
 }}return 0;
}
int load(int s,int ch,int start,int count,int index){int n=s<2?cfgv[0]:cfgv[1];if(s<0||s>2||ch<0||ch>=cfgv[2]||start<0||start+count>n||count<0||count>512)abort();memcpy(&mem[0][index],streams[s]+ch*n+start,count*4);return 0;}
int store(int s,int ch,int start,int count,int index){int n=s==1?cfgv[0]:cfgv[1];if(s<1||s>3||ch<0||ch>=cfgv[2]||start<0||start+count>n||count<0||count>512)abort();memcpy(streams[s]+ch*n+start,&mem[0][index],count*4);return 0;}
int poll(int p){if(p/100!=stage){stage=p/100;fprintf(stderr,"%d%%\n",p/10);}return 0;}
int run(void);
int main(int argc,char **argv){if(argc<7)return 2;FILE*f=fopen(argv[1],"rb");if(!f)return 3;int n=atoi(argv[3]),ch=atoi(argv[4]),pr=atoi(argv[5]),tar=atoi(argv[6]);cfgv[0]=n;cfgv[1]=(int)((int64_t)n*pr/tar);cfgv[2]=ch;cfgv[3]=pr;cfgv[4]=tar;for(int s=0;s<4;s++)streams[s]=calloc((s<2?n:cfgv[1])*ch,4);for(int i=0;i<n*ch;i++){int16_t v;if(fread(&v,2,1,f)!=1)return 4;streams[0][i]=(int)v*256;}fclose(f);int r=run();fprintf(stderr,"result=%d gain=%d peakQ8=%d frames=%d\n",r,mem[0][80],mem[0][81],cfgv[1]);if(r)return 5;f=fopen(argv[2],"wb");for(int i=0;i<cfgv[1]*ch;i++){int16_t v=streams[3][i];fwrite(&v,2,1,f);}fclose(f);
 if(argc>7){for(int s=1;s<3;s++){char p[1024];snprintf(p,sizeof(p),"%s_stream%d.pcm32",argv[7],s);f=fopen(p,"wb");fwrite(streams[s],4,(s<2?n:cfgv[1])*ch,f);fclose(f);}}
 return 0;}
