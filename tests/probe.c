#include <stdio.h>
#include <string.h>
#include <assert.h>
extern int probe(void *,int *,unsigned *);
int main(void){
 unsigned char player[0x3000]={0};
 int event[]={7,0,503,444};
 memcpy(player+0x29d0,event+2,8);
 void *targets[]={NULL,player+0x26b0,player+0x2510};
 int n=0;
 for(int down=0;down<2;down++)
 for(int t=0;t<3;t++)
 for(int x=-1;x<=1;x++)
 for(int y=-1;y<=1;y++){
    memcpy(player+0x2a00,&targets[t],8);
    player[0x29c4]=down;
    event[2]=503+x;event[3]=444+y;
    unsigned flags=4;
    assert(probe(player,event,&flags)==((x||y)?2:1));
    assert(flags==(4+(!x&&!y&&t==2)));
    assert(probe(player,event,NULL)==((x||y)?2:1));
    n++;
 }
 for(int type=1;type<=6;type++){
    event[0]=type;event[2]=0;event[3]=0;
    unsigned flags=0;
    assert(probe(player,event,&flags)==2 && !flags && event[2]==503 && event[3]==444);
    n++;
 }
 printf("%d cases passed\n",n);
}
