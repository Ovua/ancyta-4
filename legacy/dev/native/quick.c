int cfg(int i);int poll(int p);int load(int s,int ch,int pos,int n,int index);int store(int s,int ch,int pos,int n,int index);
int block_read(int s,int ch,int pos,int n,int index);int store_raw(int s,int ch,int pos,int n,int index);int packring(int ch,int pos,int n);int guide(int lo,int hi,int ov,int chans);int corr(int offset,int step);
int render(int ch,int pos,int off,int n,int mix,int ov);int tail(int ch,int pos,int ov,int length);int setfade(int n);int copyout(int n);
int rd(int b,int i);int wr(int b,int i,int value);
int length,olen,chans,prior,target,cachetop,hop,ov,tol,ip,rem,stepbase,steprem,lo,hi,ideal,prev;
int ab(int a){return a<0?-a:a;}int mn(int a,int b){return a<b?a:b;}int mx(int a,int b){return a>b?a:b;}
int fill(int end){int n,ch;if(end>length)end=length;while(cachetop<end){n=mn(1024,end-cachetop);for(ch=0;ch<chans;ch++){if(block_read(0,ch,cachetop,n,3584)<0)return -31;}cachetop+=n;}return 0;}
int rank(int p,int step){return corr(p,step)-ab(lo+p-ideal)/4;}
int seek(void){
 int i,j,b1,b2,s1,s2,s,best,score,p,maxoff;
 maxoff=hi-lo;b1=mx(0,mn(maxoff,ideal-lo));s1=-32768;
 for(i=0;i<=maxoff;i+=32){s=rank(i,32);wr(0,5120+i/32,s);if(s>s1){s1=s;b1=i;}}
 p=mx(0,mn(maxoff,ideal-lo));s=rank(p,32);if(s>s1){s1=s;b1=p;}
 s=rank(maxoff,32);if(s>s1){s1=s;b1=maxoff;}
 b2=b1;s2=-32768;
 for(i=0;i<=maxoff;i+=32){s=rd(0,5120+i/32);if(ab(i-b1)>=32 && s>s2){s2=s;b2=i;}}
 best=b1;score=-32768;
 for(j=0;j<2;j++)for(i=-16;i<=16;i+=4){p=(j==0?b1:b2)+i;if(p>=0 && p<=maxoff){s=rank(p,16);if(s>score){score=s;best=p;}}}
 b1=best;score=-32768;
 for(i=-3;i<=3;i++){p=b1+i;if(p>=0 && p<=maxoff){s=rank(p,4);if(s>score){score=s;best=p;}}}
 return lo+best;
}
int percent(int p,int total){if(total<2147483)return p*1000/total;return p/(total/1000+1);}
int identity(void){int p,ch,n;for(p=0;p<length;p+=1024){n=mn(1024,length-p);for(ch=0;ch<chans;ch++){if(load(0,ch,p,n,3584)<0)return -31;copyout(n);if(store(3,ch,p,n,3584)<0)return -31;}if(poll(percent(p,length))<0)return -22;}return 0;}
int run(void){
 int op,cnt,best,mix,r,t,n,ch,g,nsteps,lastcnt,lastpos,block;
 length=cfg(0);olen=cfg(1);chans=cfg(2);prior=cfg(3);target=cfg(4);cachetop=0;
 if(length<32 || olen<32 || chans<1 || chans>2 || prior<=0 || target<=0 || target*2<prior || target>prior*2)return -9;
 if(prior==target)return identity();
 hop=3072;ov=2048;tol=768;
 if(length<8192){hop=1024;ov=1024;tol=256;}
 if(length<2048){hop=256;ov=256;tol=64;}
 while(hop>64 && olen<2*hop){hop=hop/2;ov=hop;tol=hop/4;}
 nsteps=(olen-1)/hop;lastcnt=olen-nsteps*hop;lastpos=length-lastcnt;
 if(nsteps<1 || lastpos<1)return -9;
 stepbase=lastpos/nsteps;steprem=lastpos%nsteps;ip=0;rem=0;prev=-1;block=0;
 for(op=0;op<olen;op+=hop){
  cnt=mn(hop,olen-op);ideal=ip;
  if(op==0)best=0;
  else if(olen-op<=hop)best=mx(prev+1,length-cnt);
  else {
   lo=mx(prev+1,mx(0,ideal-tol));hi=mn(length-cnt,ideal+tol);hi=mn(hi,lastpos-(nsteps-block));
   if(hi<lo)return -32;
   if(fill(hi+ov)<0)return -31;
   g=guide(lo,hi,ov,chans);
   best=g==0?mx(lo,mn(hi,ideal)):seek();
  }
  if(best<0 || best+cnt>length || (op && best<=prev))return -32;
  if(fill(best+cnt+ov)<0)return -31;
  mix=op==0?0:mn(ov,cnt);setfade(mix);
  for(ch=0;ch<chans;ch++){
   for(t=0;t<cnt;t+=1024){n=mn(1024,cnt-t);render(ch,best,t,n,mix,ov);if(store_raw(3,ch,op+t,n,3584)<0)return -31;}
   tail(ch,best+hop,ov,length);
  }
  prev=best;ip+=stepbase;rem+=steprem;if(rem>=nsteps){ip++;rem-=nsteps;}block++;
  if(poll(percent(op+cnt,olen))<0)return -22;
 }
 return 0;
}
