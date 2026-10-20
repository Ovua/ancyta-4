int cfg(int index);int load(int stream,int ch,int pos,int n,int index);int wr(int bank,int index,int val);int fft(int bank,int n,int inverse);
int window_block(int bank,int offset,int src,int count,int direction,int size);
int frame(int stream,int bank,int ch,int center,int n){
 int len,at,q,dir,count,left,offset,start;
 len=cfg(0);at=center-n/2;offset=0;
 while(offset<n){
  q=at;dir=1;
  while(q<0 || q>=len){if(q<0){q=-q;dir=-dir;}if(q>=len){q=2*(len-1)-q;dir=-dir;}}
  count=dir>0?len-q:q+1;left=n-offset;if(count>left)count=left;if(count>512)count=512;
  start=dir>0?q:q-count+1;
  if(load(stream,ch,start,count,3584)<0){wr(0,1041,-31);return -31;}
  window_block(bank,offset,dir>0?3584:3584+count-1,count,dir,n);
  at+=count;offset+=count;
 }
 fft(bank,n,0);return 0;
}
