#ifndef ALGOS_H
#define ALGOS_H
#include <stddef.h>
#include "kernels.h"

typedef double (*any_fn)(const void *x, size_t n);

#define WRAP(name)                                                          \
    static double wf_##name(const void *x, size_t n)                        \
    { return (double)sum_##name##_f((const float *)x, n); }                 \
    static double wd_##name(const void *x, size_t n)                        \
    { return sum_##name##_d((const double *)x, n); }
ALGO_LIST(WRAP)
#undef WRAP

typedef struct { const char *name; any_fn f, d; } algo_t;

#define ENTRY(name) { #name, wf_##name, wd_##name },
static const algo_t ALGOS[] = { ALGO_LIST(ENTRY) };
#undef ENTRY
#define N_ALGOS (sizeof ALGOS / sizeof ALGOS[0])

#endif
