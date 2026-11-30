#include <stdio.h>
#include <stdlib.h>
#include "algos.h"

int main(int argc, char **argv)
{
    if (argc != 3) {
        fprintf(stderr, "usage: %s <f|d> <file>\n", argv[0]);
        return 1;
    }
    int    isf = argv[1][0] == 'f';
    size_t esz = isf ? sizeof(float) : sizeof(double);

    FILE *fp = fopen(argv[2], "rb");
    if (!fp) { perror("fopen"); return 1; }
    fseek(fp, 0, SEEK_END);
    long sz = ftell(fp);
    rewind(fp);
    size_t n = (size_t)sz / esz;
    void *buf = malloc((size_t)sz ? (size_t)sz : 1);
    if (!buf || fread(buf, esz, n, fp) != n) { fprintf(stderr, "read error\n"); return 1; }
    fclose(fp);

    for (size_t a = 0; a < N_ALGOS; a++) {
        double r = (isf ? ALGOS[a].f : ALGOS[a].d)(buf, n);
        printf("%s,%a\n", ALGOS[a].name, r);
    }
    free(buf);
    return 0;
}
