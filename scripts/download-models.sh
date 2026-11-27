#!/usr/bin/env bash
set -euo pipefail

cd ltx.cpp
# The models.sh script lives in the repo root
if [ ! -f "models/ltxv-2b-*-Q4_K_M.gguf" ]; then
  chmod +x models.sh
  ./models.sh --quant Q4_K_M
fi
cd ..

# Create a symlink so run-inference can find them easily
ln -sf ltx.cpp/models models