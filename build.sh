#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

CCS=${CCS:-"gcc clang"}
EXTRA=${EXTRA:-}
HCC=${HCC:-gcc}
SUFFIX=${SUFFIX:-}
mkdir -p build/reports build/asm

for cc in $CCS; do
  command -v "$cc" >/dev/null || { echo "skip $cc (not installed)"; continue; }
  for fm in O3 O3fast; do
    for ar in generic native; do
      tag="${cc}_${fm}_${ar}${SUFFIX:+_$SUFFIX}"
      F="-O3"; [ "$fm" = O3fast ] && F="-O3 -ffast-math"
      A="";    [ "$ar" = native ] && A="-march=native"

      $cc $F $A $EXTRA -c kernels.c -o "build/kernels_$tag.o"

      $HCC -O2 bench.c        "build/kernels_$tag.o" -o "build/bench_$tag"
      $HCC -O2 acc.c          "build/kernels_$tag.o" -o "build/acc_$tag"
      $HCC -O2 test_kernels.c "build/kernels_$tag.o" -o "build/test_$tag" -lm

      if [ "$cc" = clang ]; then
        $cc $F $A $EXTRA -c kernels.c -o /dev/null \
            -Rpass='loop-vectorize|slp-vectorizer' \
            -Rpass-missed=loop-vectorize -Rpass-analysis=loop-vectorize \
            2> "build/reports/$tag.txt" || true
      else
        $cc $F $A $EXTRA -c kernels.c -o /dev/null \
            -fopt-info-vec-optimized-missed \
            2> "build/reports/$tag.txt" || true
      fi
      $cc $F $A $EXTRA -S -fno-asynchronous-unwind-tables kernels.c -o "build/asm/kernels_$tag.s"

      echo "built $tag"
    done
  done
done
