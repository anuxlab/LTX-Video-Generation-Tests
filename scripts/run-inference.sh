#!/usr/bin/env bash
set -euo pipefail

while [[ $# -gt 0 ]]; do
  case $1 in
    --name)   NAME="$2"; shift 2;;
    --prompt) PROMPT="$2"; shift 2;;
    --frames) FRAMES="$2"; shift 2;;
    --height) HEIGHT="$2"; shift 2;;
    --width)  WIDTH="$2"; shift 2;;
    --steps)  STEPS="$2"; shift 2;;
    --cfg)    CFG="$2"; shift 2;;
    *) echo "Unknown option: $1"; exit 1;;
  esac
done

MODELS_DIR="ltx.cpp/models"
BINARY="./ltx-generate"

# ── FIX 1: explicitly prefer the *video* VAE, never the audio one ──
# DIT=$(find "$MODELS_DIR" -maxdepth 1 -name 'ltx-*-Q4_K_M.gguf'     2>/dev/null | head -1 || true)
DIT=$(find "$MODELS_DIR" -maxdepth 1 -name 'ltx-*-Q*_K*.gguf' 2>/dev/null | head -1 || true)
VAE=$(find "$MODELS_DIR" -maxdepth 1 -name '*video_vae*.safetensors' 2>/dev/null | head -1 || true)
T5=$( find "$MODELS_DIR" -maxdepth 1 -name 't5-*.gguf'             2>/dev/null | head -1 || true)

# Fallback: if only one *vae*.safetensors exists and it's NOT audio, use it.
if [[ -z "${VAE:-}" ]]; then
  VAE=$(find "$MODELS_DIR" -maxdepth 1 -name '*vae*.safetensors' \
          ! -name '*audio_vae*' 2>/dev/null | head -1 || true)
fi

if [[ -z "${DIT:-}" || -z "${VAE:-}" || -z "${T5:-}" ]]; then
  echo "❌ Model files not found in $MODELS_DIR"
  echo "  expected: ltx-*-Q4_K_M.gguf  /  *video_vae*.safetensors  /  t5-*.gguf"
  ls -la "$MODELS_DIR" 2>&1 || echo "(directory does not exist)"
  exit 1
fi

if [[ ! -x "$BINARY" ]]; then
  echo "❌ $BINARY missing or not executable"
  exit 1
fi

# ── FIX 2: normalise frames to the nearest valid 8n+1 value ──
if (( FRAMES < 1 )); then
  echo "❌ frames must be positive, got $FRAMES"; exit 1
fi
if (( FRAMES % 8 != 1 )); then
  # round UP to the next 8n+1
  NORMALIZED=$(( ((FRAMES - 1) / 8 + 1) * 8 + 1 ))
  echo "⚠️  frames=$FRAMES invalid (LTX requires 8n+1); using $NORMALIZED"
  FRAMES=$NORMALIZED
fi

echo "DiT : $DIT"
echo "VAE : $VAE"
echo "T5  : $T5"
echo "Config: frames=$FRAMES  ${WIDTH}x${HEIGHT}  steps=$STEPS  cfg=$CFG"

mkdir -p outputs
TMP_DIR="outputs/tmp_${NAME}"
mkdir -p "$TMP_DIR"

"$BINARY" \
  --dit    "$DIT" \
  --vae    "$VAE" \
  --t5     "$T5" \
  --prompt "$PROMPT" \
  --frames "$FRAMES" \
  --height "$HEIGHT" \
  --width  "$WIDTH" \
  --steps  "$STEPS" \
  --cfg    "$CFG" \
  --out    "$TMP_DIR/frame"

ffmpeg -y -framerate 24 \
  -i "$TMP_DIR/frame_%04d.ppm" \
  -c:v libx264 -pix_fmt yuv420p \
  "outputs/${NAME}.mp4"

rm -rf "$TMP_DIR"
echo "✅ Generated outputs/${NAME}.mp4"