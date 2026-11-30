#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

tag=${1:?usage: CPU=<core> ./run_bench.sh <build-tag> [reps]}
reps=${2:-15}
cpu=${CPU:?set CPU=<core number> to pin the run to one core}
bin="build/bench_$tag"
[ -x "$bin" ] || { echo "no such binary: $bin (run ./build.sh)"; exit 1; }

L1=${L1:-$(getconf LEVEL1_DCACHE_SIZE)}
L2=${L2:-$(getconf LEVEL2_CACHE_SIZE)}
L3=${L3:-$(getconf LEVEL3_CACHE_SIZE)}
for v in "$L1" "$L2" "$L3"; do
  [ "$v" -gt 0 ] 2>/dev/null || { echo "cache size unknown; set L1= L2= L3= (bytes)"; exit 1; }
done
sizes="L1:$((L1/2)) L2:$((L2/2)) L3:$((L3/2)) DRAM:$((L3*4))"

mkdir -p results
out="results/bench_$tag.csv"
echo "build,level,algo,dtype,bytes,n,calls,rep,ns_per_elem" > "$out"
for dt in f d; do
  for s in $sizes; do
    level=${s%%:*}; bytes=${s##*:}
    echo "[$tag] dtype=$dt level=$level bytes=$bytes" >&2
    taskset -c "$cpu" "$bin" "$dt" "$bytes" "$reps" | tail -n +2 \
      | awk -F, -v OFS=, -v b="$tag" -v l="$level" '{print b,l,$1,$2,$3,$4,$5,$6,$7}' >> "$out"
  done
done
echo "wrote $out"
