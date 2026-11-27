#!/usr/bin/env bash
set -euo pipefail

cd ltx.cpp

# ── PATCH: replace the buffer_id assertion with a graceful reallocation ──
GGML_ALLOC="ggml/src/ggml-alloc.c"
if grep -q 'GGML_ASSERT(talloc->buffer_id >= 0);' "$GGML_ALLOC"; then
  echo "🔧 Patching ggml-alloc.c: assert → reallocation"
  sed -i 's|GGML_ASSERT(talloc->buffer_id >= 0);|if (talloc->buffer_id < 0) { return false; }|' "$GGML_ALLOC"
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