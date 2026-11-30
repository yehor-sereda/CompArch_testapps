#ifndef KERNELS_H
#define KERNELS_H
#include <stddef.h>

#define ALGO_LIST(X) \
    X(naive)         \
    X(naive_multi)   \
    X(kahan)         \
    X(kahan_multi)   \
    X(neumaier)      \
    X(pairwise)

#define DECLARE_KERNELS(name)                       \
    float  sum_##name##_f(const float  *x, size_t n); \
    double sum_##name##_d(const double *x, size_t n);
ALGO_LIST(DECLARE_KERNELS)
#undef DECLARE_KERNELS

#endif
