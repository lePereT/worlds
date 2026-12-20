/* Runs only statically linked leaves. No loading of externally supplied code. */
#include <inttypes.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>
typedef int64_t (*fn)(int64_t,const int64_t *);
struct leaf { const char *hex; fn start; const unsigned char *end; };
#include "leaves.h"
extern int64_t probe(int64_t,const int64_t *,fn,int *);
static int64_t number(const char *s) {
    errno=0;
    char *end;
    intmax_t x=strtoimax(s,&end,10);
    if (errno || end==s || *end || x<INT32_MIN || x>INT32_MAX) exit(2);
    return x;
}
int main(int argc,char **argv) {
    if (argc!=5) return 2;
    const int64_t env[]={number(argv[3]),number(argv[4])};
    for (size_t i=0;i<sizeof leaves/sizeof leaves[0];i++) {
        const struct leaf *f=leaves+i;
        if (strcmp(argv[1],f->hex)!=0) continue;
        const unsigned char *start=(const unsigned char *)(uintptr_t)f->start;
        size_t size=(uintptr_t)f->end-(uintptr_t)start;
        if (size*2!=strlen(f->hex)) return 3;
        for (size_t j=0;j<size;j++) {
            char pair[3];
            snprintf(pair,sizeof pair,"%02x",start[j]);
            if (strncmp(pair,f->hex+2*j,2)) return 4;
        }
        int kept=0;
        int64_t answer=probe(number(argv[2]),env,f->start,&kept);
        printf("%s %" PRId64 " %d\n",f->hex,answer,kept);
        return 0;
    }
    return 5;
}
