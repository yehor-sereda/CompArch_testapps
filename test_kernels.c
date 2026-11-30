#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include "kernels.h"

static int fails = 0;
#define CHECK(cond, msg)                                    \
    do {                                                    \
        if (cond) printf("  OK    %s\n", msg);              \
        else { printf("  FAIL  %s\n", msg); fails++; }      \
    } while (0)

static unsigned long long st = 0x9E3779B97F4A7C15ULL;
static double rnd01(void)
{
    st ^= st << 13; st ^= st >> 7; st ^= st << 17;
    return (double)(st >> 11) * (1.0 / 9007199254740992.0);
}

#define DEFINE_TESTS(T, S, U, BIG, TOL, LOGN)                                      \
static void test_##S(void)                                                     \
{                                                                              \
    printf("== %s ==\n", #T);                                                  \
    {                                                                          \
        T a[4] = { 1, BIG, 1, -BIG };                                          \
        printf("  [cancel] exact=2  naive=%g kahan=%g neumaier=%g pairwise=%g\n", \
               (double)sum_naive_##S(a, 4), (double)sum_kahan_##S(a, 4),       \
               (double)sum_neumaier_##S(a, 4), (double)sum_pairwise_##S(a, 4));\
        CHECK(sum_neumaier_##S(a, 4) == 2, "neumaier gives 2 on {1,BIG,1,-BIG}"); \
    }                                                                          \
    {                                                                          \
        size_t n = (size_t)1 << (LOGN);                                            \
        T *v = malloc(n * sizeof(T));                                          \
        for (size_t i = 0; i < n; i++) v[i] = (T)0.1;                          \
        long double exact = ldexpl((long double)(T)0.1, (LOGN));                   \
        printf("  [2^%d x 0.1]  rel.error in units of u:\n", (LOGN));                  \
        double e_naive = 0, e_kahan = 0, e_neum = 0, e_km = 0;                 \
        struct { const char *nm; T r; } res[] = {                              \
            { "naive",       sum_naive_##S(v, n) },                            \
            { "naive_multi", sum_naive_multi_##S(v, n) },                      \
            { "kahan",       sum_kahan_##S(v, n) },                            \
            { "kahan_multi", sum_kahan_multi_##S(v, n) },                      \
            { "neumaier",    sum_neumaier_##S(v, n) },                         \
            { "pairwise",    sum_pairwise_##S(v, n) } };                       \
        for (int k = 0; k < 6; k++) {                                          \
            double e = (double)(fabsl((long double)res[k].r - exact) / exact / (U)); \
            printf("    %-12s %10.3f\n", res[k].nm, e);                        \
            if (k == 0) e_naive = e;                                           \
            if (k == 2) e_kahan = e;                                           \
            if (k == 3) e_km = e;                                              \
            if (k == 4) e_neum = e;                                            \
        }                                                                      \
        CHECK(e_kahan <= 8 && e_km <= 8 && e_neum <= 8,                        \
              "kahan, kahan_multi, neumaier within 8u");                       \
        CHECK(e_naive > 8, "naive is visibly worse than 8u (sanity of the test)"); \
        free(v);                                                               \
    }                                                                          \
    {                                                                          \
        size_t ns[] = { 0, 1, 2, 7, 17, 100, 1003 };                           \
        int ok = 1;                                                            \
        for (size_t t = 0; t < sizeof ns / sizeof ns[0]; t++) {                \
            size_t n = ns[t];                                                  \
            T *v = malloc((n + 1) * sizeof(T));                                \
            long double ref = 0;                                               \
            for (size_t i = 0; i < n; i++) { v[i] = (T)rnd01(); ref += v[i]; } \
            T r[6] = { sum_naive_##S(v, n), sum_naive_multi_##S(v, n),         \
                       sum_kahan_##S(v, n), sum_kahan_multi_##S(v, n),         \
                       sum_neumaier_##S(v, n), sum_pairwise_##S(v, n) };       \
            for (int k = 0; k < 6; k++) {                                      \
                long double err = fabsl((long double)r[k] - ref);              \
                if (n == 0 ? r[k] != 0 : err > (TOL) * ref) {                  \
                    printf("    tail mismatch: n=%zu algo#%d got %.10Lg ref %.10Lg\n", \
                           n, k, (long double)r[k], ref);                      \
                    ok = 0;                                                    \
                }                                                              \
            }                                                                  \
            free(v);                                                           \
        }                                                                      \
        CHECK(ok, "all kernels agree with long double reference for n in {0,1,2,7,17,100,1003}"); \
    }                                                                          \
}

DEFINE_TESTS(float,  f, 5.9604644775390625e-08, 1e30f, 1e-3L, 12)
DEFINE_TESTS(double, d, 1.1102230246251565e-16, 1e100, 1e-10L, 20)

int main(void)
{
    test_f();
    test_d();
    printf("\n%s (%d failed checks)\n", fails ? "SOME CHECKS FAILED" : "ALL OK", fails);
    return fails ? 1 : 0;
}
