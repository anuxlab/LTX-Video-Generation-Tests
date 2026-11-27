# #!/usr/bin/env bash
# set -euo pipefail

# cd ltx.cpp
# chmod +x models.sh
# ./models.sh --quant Q4_K_M
# cd ..

#!/usr/bin/env bash
set -euo pipefail

cd ltx.cpp
chmod +x models.sh
./models.sh --quant Q2_K
cd ..

MODELS="ltx.cpp/models"
KEEP_PATTERNS=(
  'ltx-*-Q*_K*.gguf'
  '*video_vae*.safetensors'
  't5-*.gguf'
)

echo "──── pruning unused model files ────"
shopt -s nullglob
for f in "$MODELS"/*; do
  base=$(basename "$f")
  keep=false
  for p in "${KEEP_PATTERNS[@]}"; do
    [[ "$base" == $p ]] && { keep=true; break; }
  done
  if ! $keep; then
    echo "removing $base"
    rm -f "$f"
  fi
done

echo "──── remaining models ────"
du -h "$MODELS"/*
du -sh "$MODELS"