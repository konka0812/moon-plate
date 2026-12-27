#!/bin/sh
# 重新编译 MoonBit 库为 JS 并更新网页调用的产物。
# 用法：在仓库根目录执行 sh web/build.sh（需 moon 在 PATH 中）
set -e
cd "$(dirname "$0")/.."
moon build --target js --release web
cp _build/js/release/build/web/web.js web/moon-plate.js
echo "updated web/moon-plate.js"
