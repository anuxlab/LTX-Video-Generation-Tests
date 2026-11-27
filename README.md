# LTX-Video-Generation-Tests
Generating short videos using LTX-Video

This repo demonstrates parallel video generation with **LTX‑Video** (via the experimental `ltx.cpp` C++ port) on **free GitHub Actions runners**.

## Prerequisites
- The workflow runs on `ubuntu-latest` (CPU only).
- It uses **Q4_K_M** GGUF weights to fit within 16 GB RAM.
- Output videos are committed to `outputs/` automatically.

## Trigger a run
1. Go to the **Actions** tab.
2. Select **Generate LTX videos (CPU)**.
3. Click **Run workflow**.
4. (Optional) Edit `configs/test-cases.json` to add/remove prompts.

## Limitations
- CPU inference is **extremely slow**. The default 16‑frame, 256×256 clips may take **20–40 minutes** per job on a free runner.
- The `ltx.cpp` project is **experimental**; expect occasional build failures.
- Free runners have a **6‑hour job timeout** – keep `frames` and `steps` low.
- Model download (~4 GB) is cached between runs; the first run may take longer.