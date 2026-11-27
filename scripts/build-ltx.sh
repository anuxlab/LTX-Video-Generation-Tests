#!/usr/bin/env bash
set -euo pipefail

cd ltx.cpp
mkdir -p build
cd build
cmake .. \
  -DLTX_METAL=OFF \
  -DCMAKE_BUILD_TYPE=Release \
  -DGGML_SCHED_NO_REALLOC=ON
cmake --build . --config Release -j"$(nproc)"
cp ltx-generate ../../ltx-generate
chmod +x ../../ltx-generate