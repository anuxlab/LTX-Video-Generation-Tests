#!/usr/bin/env bash
set -euo pipefail

if [ ! -d "ltx.cpp" ]; then
  git clone --depth 1 https://github.com/audiohacking/ltx.cpp.git
fi
cd ltx.cpp

mkdir -p build
cd build
cmake .. -DLTX_METAL=OFF -DCMAKE_BUILD_TYPE=Release
cmake --build . --config Release -j"$(nproc)"

cp ltx-generate ../../ltx-generate
chmod +x ../../ltx-generate