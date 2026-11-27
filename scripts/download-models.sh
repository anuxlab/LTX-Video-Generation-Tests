#!/usr/bin/env bash
set -euo pipefail

cd ltx.cpp
chmod +x models.sh
./models.sh --quant Q4_K_M
cd ..