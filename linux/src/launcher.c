#define _GNU_SOURCE
#include <stdlib.h>
#include <stdio.h>
#include <unistd.h>
#include <libgen.h>
#include <string.h>
int main(void) {
    char *path=realpath("/proc/self/exe",NULL), *script=NULL;
    if(!path) return 1;
    char *title=strdup(basename(path));
    if(!title || asprintf(&script,"%s/src/run.sh",dirname(path))<0) return 1;
    execlp("gnome-terminal","gnome-terminal","--title",title,"--","/bin/bash",script,title,(char*)NULL);
    perror("gnome-terminal");
    return 1;
}
