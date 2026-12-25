#!/usr/bin/env bash
# tCamKit – dựng assets/tcc_assets.res (biểu tượng Lucide, logo, phông) + tcc.ico / tcc.icns từ assets/brand/tcc-logo.svg.
# Cần: python3 (cairosvg, pillow), npm. Ghi .res bằng lazres nếu có (đi kèm Lazarus), không thì scripts/make_res.py.
set -euo pipefail
cd "$(dirname "$0")/.."
TMP=$(mktemp -d)
( cd "$TMP" && npm pack lucide-static@1.86.0 --silent >/dev/null && tar xzf lucide-static-*.tgz )
python3 scripts/gen_assets.py "$TMP/package/icons"
rm -f assets/tcc_assets.res
if command -v lazres >/dev/null 2>&1; then
  # lazres nhận tham số "file=TÊN" và GHI ĐÈ tệp .res mỗi lần gọi → phải gọi đúng MỘT lần: nâng bộ đệm xargs (mặc định 128 KB –
  # đường dẫn dài sẽ bị chia lô, chỉ còn lô cuối) và dừng nếu vẫn bị chia
  xargs -s 2000000 -x -a assets/gen/reslist.txt lazres assets/tcc_assets.res >/dev/null
else
  python3 scripts/make_res.py assets/gen/reslist.txt assets/tcc_assets.res
fi
rm -rf "$TMP"
ls -la assets/tcc_assets.res tcc.ico
