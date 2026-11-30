#define FN(base)   CAT3(sum_, base, SFX)
#define PRIV(base) CAT3(priv_, base, SFX)

#ifndef KAHAN_STEP
#define KAHAN_STEP(s, c, v)               \
    do {                                  \
        T y_ = (v) - (c);                 \
        T t_ = (s) + y_;                  \
        (c)  = (t_ - (s)) - y_;           \
        (s)  = t_;                        \
    } while (0)
#define ABS(v) ((v) < 0 ? -(v) : (v))
#endif

T FN(naive)(const T *restrict x, size_t n)
{
    T s = 0;
    for (size_t i = 0; i < n; i++)
        s += x[i];
    return s;
}

T FN(naive_multi)(const T *restrict x, size_t n)
{
    T acc[NACC];
    for (int j = 0; j < NACC; j++)
        acc[j] = 0;

    size_t i = 0;
    for (; i + NACC <= n; i += NACC)
        for (int j = 0; j < NACC; j++)
            acc[j] += x[i + j];
    for (int j = 0; i + j < n; j++)
        acc[j] += x[i + j];

    T s = 0;
    for (int j = 0; j < NACC; j++)
        s += acc[j];
    return s;
}

T FN(kahan)(const T *restrict x, size_t n)
{
    T s = 0, c = 0;
    for (size_t i = 0; i < n; i++)
        KAHAN_STEP(s, c, x[i]);
    return s;
}

T FN(kahan_multi)(const T *restrict x, size_t n)
{
    T S[NACC], C[NACC];
    for (int j = 0; j < NACC; j++) {
        S[j] = 0;
        C[j] = 0;
    }

    size_t i = 0;
    for (; i + NACC <= n; i += NACC)
        for (int j = 0; j < NACC; j++)
            KAHAN_STEP(S[j], C[j], x[i + j]);
    for (int j = 0; i + j < n; j++)
        KAHAN_STEP(S[j], C[j], x[i + j]);

    T s = 0, c = 0;
    for (int j = 0; j < NACC; j++) {
        KAHAN_STEP(s, c, S[j]);
        KAHAN_STEP(s, c, -C[j]);
    }
    return s;
}

T FN(neumaier)(const T *restrict x, size_t n)
{
    if (n == 0)
        return 0;
    T s = x[0], c = 0;
    for (size_t i = 1; i < n; i++) {
        T v = x[i];
        T t = s + v;
        if (ABS(s) >= ABS(v))
            c += (s - t) + v;
        else
            c += (v - t) + s;
        s = t;
    }
    return s + c;
}

static T PRIV(pairwise_rec)(const T *x, size_t n)
{
    if (n <= PW_BLOCK) {
        T s = 0;
        for (size_t i = 0; i < n; i++)
            s += x[i];
        return s;
    }
    size_t h = n / 2;
    return PRIV(pairwise_rec)(x, h) + PRIV(pairwise_rec)(x + h, n - h);
}

T FN(pairwise)(const T *restrict x, size_t n)
{
    return PRIV(pairwise_rec)(x, n);
}
