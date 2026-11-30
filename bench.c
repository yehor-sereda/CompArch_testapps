#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <time.h>
#include "algos.h"

static volatile double sink;

static double now_ns(void)
{
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC_RAW, &ts);
    return (double)ts.tv_sec * 1e9 + (double)ts.tv_nsec;
}

static uint64_t rs = 88172645463325252ULL;
static double rnd01(void)
{
    rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17;
    return (double)(rs >> 11) * (1.0 / 9007199254740992.0);
}

int main(int argc, char **argv)
{
    if (argc < 4) {
        fprintf(stderr, "usage: %s <f|d> <bytes> <reps> [target_ms=30]\n", argv[0]);
        return 1;
    }
    int    isf       = argv[1][0] == 'f';
    size_t esz       = isf ? sizeof(float) : sizeof(double);
    size_t bytes     = strtoull(argv[2], NULL, 10);
    int    reps      = atoi(argv[3]);
    double target_ns = (argc > 4 ? atof(argv[4]) : 30.0) * 1e6;
    size_t n         = bytes / esz;
    if (n < 64) { fprintf(stderr, "working set too small\n"); return 1; }

    void *buf = aligned_alloc(64, ((n * esz + 63) / 64) * 64);
    if (!buf) { perror("aligned_alloc"); return 1; }
    for (size_t i = 0; i < n; i++) {
        double v = rnd01();
        if (isf) ((float *)buf)[i] = (float)v; else ((double *)buf)[i] = v;
    }

    long calls[N_ALGOS];
    for (size_t a = 0; a < N_ALGOS; a++) {
        any_fn fn = isf ? ALGOS[a].f : ALGOS[a].d;
        sink += fn(buf, n);
        double best = 1e30;
        for (int k = 0; k < 3; k++) {
            double t0 = now_ns();
            sink += fn(buf, n);
            double dt = now_ns() - t0;
            if (dt < best) best = dt;
        }
        if (best < 1) best = 1;
        calls[a] = (long)(target_ns / best) + 1;
    }

    printf("algo,dtype,bytes,n,calls,rep,ns_per_elem\n");
    for (int r = 0; r < reps; r++) {
        for (size_t k = 0; k < N_ALGOS; k++) {
            size_t a  = (k + (size_t)r) % N_ALGOS;
            any_fn fn = isf ? ALGOS[a].f : ALGOS[a].d;
            double acc = 0;
            double t0 = now_ns();
            for (long c = 0; c < calls[a]; c++)
                acc += fn(buf, n);
            double t1 = now_ns();
            sink += acc;
            printf("%s,%c,%zu,%zu,%ld,%d,%.6f\n", ALGOS[a].name, isf ? 'f' : 'd',
                   n * esz, n, calls[a], r, (t1 - t0) / ((double)calls[a] * (double)n));
        }
    }
    free(buf);
    return 0;
}
