#!/usr/bin/env bash
set -euo pipefail

if [ ! -d "ltx.cpp/.git" ]; then
  rm -rf ltx.cpp
  git clone --depth 1 https://github.com/audiohacking/ltx.cpp.git
fi

cd ltx.cpp
git submodule update --init --recursive