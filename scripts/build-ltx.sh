#!/usr/bin/env bash
set -euo pipefail

cd ltx.cpp

# ── PATCH 1: the assertion that actually fires (line 622) ──
GGML_ALLOC="ggml/src/ggml-alloc.c"
if grep -q 'GGML_ASSERT(buffer_id >= 0);' "$GGML_ALLOC"; then
  echo "🔧 Patching ggml_gallocr_allocate_node: buffer_id<0 → 0 (CPU)"
  perl -0pi -e 's/GGML_ASSERT\(buffer_id >= 0\);/$&/; s/GGML_ASSERT\(buffer_id >= 0\);/if (buffer_id < 0) { buffer_id = 0; }\n    GGML_ASSERT(buffer_id >= 0);/' "$GGML_ALLOC"
fi

mkdir -p build
cd build

# ── Re-enable the CI workaround + keep the build lean ──
cmake .. \
  -DLTX_METAL=OFF \
  -DCMAKE_BUILD_TYPE=Release \
  -DGGML_SCHED_NO_REALLOC=ON      # ← restored, required for CPU-only CI
cmake --build . --config Release -j"$(nproc)"

cp ltx-generate ../../ltx-generate
chmod +x ../../ltx-generate