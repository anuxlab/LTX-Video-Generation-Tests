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

# DiT: Q2_K is the smallest GGUF quant available for the 22B
#      (~8 GB instead of ~12.4 GB for Q4_K_M)
./models.sh --quant Q2_K

# T5: models.sh pulls Q8_0 by default (~5 GB). Fetch a smaller quant
#      if the script supports it; otherwise remove this block.
if ./models.sh --help 2>&1 | grep -qi 't5.*quant\|--t5-quant'; then
  ./models.sh --t5-quant Q4_K_M || true
fi

cd ..