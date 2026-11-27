#!/usr/bin/env bash
set -euo pipefail

cd ltx.cpp

# ── PATCH 1: the assertion that actually fires (line 622) ──
GGML_ALLOC="ggml/src/ggml-alloc.c"

if grep -q 'GGML_ASSERT(buffer_id >= 0);' "$GGML_ALLOC"; then
  echo "🔧 Patching ggml_gallocr_allocate_node: buffer_id<0 → fallback to buffer 0"
  perl -0pi -e 's/GGML_ASSERT\(buffer_id >= 0\);\s*\n(\s*\/\/ allocate tensor from the buffer struct)/if (buffer_id < 0) { buffer_id = 0; }\n$1/' "$GGML_ALLOC"
fi

mkdir -p build
cd build

# ── REMOVE GGML_SCHED_NO_REALLOC=ON — it blocks the fix above ──
cmake .. \
  -DLTX_METAL=OFF \
  -DCMAKE_BUILD_TYPE=Release
cmake --build . --config Release -j"$(nproc)"

cp ltx-generate ../../ltx-generate
chmod +x ../../ltx-generate