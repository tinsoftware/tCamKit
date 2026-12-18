#!/usr/bin/env bash
# tCamKit – dựng Hướng dẫn sử dụng nhúng trong app: docs/*.md → assets/guide/*.html → assets/tcc_guide.res (lazres).
# Sửa docs/huong-dan-su-dung.md / docs/user-guide.md xong chạy lại script này rồi commit.
set -euo pipefail
cd "$(dirname "$0")/.."
python3 scripts/gen_guide.py
rm -f assets/tcc_guide.res
if command -v lazres >/dev/null 2>&1; then
  xargs -a assets/guide/reslist.txt lazres assets/tcc_guide.res >/dev/null
else
  python3 scripts/make_res.py assets/guide/reslist.txt assets/tcc_guide.res
fi
ls -la assets/tcc_guide.res
