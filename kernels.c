#include <stddef.h>
#include "kernels.h"

#ifndef NACC_F
#define NACC_F 16
#endif
#ifndef NACC_D
#define NACC_D 16
#endif
#ifndef PW_BLOCK
#define PW_BLOCK 128
#endif

#define CAT3_(a, b, c) a##b##c
#define CAT3(a, b, c)  CAT3_(a, b, c)

#define T    float
#define SFX  _f
#define NACC NACC_F
#include "kernels_impl.h"
#undef T
#undef SFX
#undef NACC

#define T    double
#define SFX  _d
#define NACC NACC_D
#include "kernels_impl.h"
#undef T
#undef SFX
#undef NACC
