#!/usr/bin/env bash
# 编译时间线索引版 PDF（XeLaTeX）
# 用法：  bash build.sh
# 依赖：  TeX Live 或 MacTeX（需包含 xelatex、ctex、xeCJK、fontspec 等）
set -euo pipefail

cd "$(dirname "$0")"

TEX="关于东京大学中国留学生集体网暴指控的回应与事实核对_时间线索引版.tex"
JOB="时间线索引版"

if ! command -v xelatex >/dev/null 2>&1; then
  echo "错误：未找到 xelatex。请先安装 TeX Live / MacTeX。" >&2
  exit 1
fi

# 每次编译生成一个随机构建标识，注入 PDF 元数据，保证每次输出的 hash 都不同。
# （可用 BUILD_ID 环境变量覆盖；留空则用随机 UUID。）
RID="${BUILD_ID:-$(uuidgen | tr -d '-')}"
# 输出文件名以当前时间戳命名（YYYYMMDD_HHMMSS）
TS="$(date +%Y%m%d_%H%M%S)"
echo "构建标识 BuildID = $RID"

# 跑两遍，保证目录（TOC）、页码索引、超链接都正确
# 编译时用固定 jobname（保持 aux/toc 稳定，不产生一堆中间文件）
xelatex -interaction=nonstopmode -halt-on-error -jobname="$JOB" "\def\BuildID{$RID}\input{$TEX}"
xelatex -interaction=nonstopmode -halt-on-error -jobname="$JOB" "\def\BuildID{$RID}\input{$TEX}"

# 最终产物按时间戳命名
OUT="${JOB}_${TS}.pdf"
mv -f "${JOB}.pdf" "$OUT"

echo ""
echo "完成 -> ${OUT}"
