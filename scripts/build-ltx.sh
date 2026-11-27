#!/usr/bin/env bash
set -euo pipefail

# Clone ltx.cpp (or update if already present)
if [ ! -d "ltx.cpp" ]; then
  git clone --depth 1 https://github.com/audiohacking/ltx.cpp.git
fi
cd ltx.cpp

# CPU‑only build (no CUDA, no Metal)
mkdir -p build
cd build
cmake .. -DLTX_METAL=OFF -DCMAKE_BUILD_TYPE=Release
cmake --build . --config Release -j"$(nproc)"

# Copy the binary to a known location
cp ltx-generate ../../ltx-generate