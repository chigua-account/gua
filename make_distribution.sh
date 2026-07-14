#!/usr/bin/env bash
# 生成"分发版"PDF：用 Ghostscript 把图片下采样到指定 DPI，大幅压缩体积。
# 原始 XeLaTeX 输出约 19MB，200dpi 版约 3–4MB，150dpi 版更小。
#
# 用法：
#   bash make_distribution.sh            # 自动取最新的 时间线索引版_*.pdf，生成 200dpi + 150dpi
#   bash make_distribution.sh 某个.pdf 200   # 指定输入，只生成 200dpi
#
# 输出文件名以当前时间戳命名（YYYYMMDD_HHMMSS）。
# 依赖：Ghostscript（命令 gs）。macOS: brew install ghostscript
set -euo pipefail
cd "$(dirname "$0")"

if ! command -v gs >/dev/null 2>&1; then
  echo "错误：未找到 gs（Ghostscript）。macOS 可用 brew install ghostscript 安装。" >&2
  exit 1
fi

# 不传输入则自动取最新一次 build.sh 产出的（按修改时间排序取最新）
INPUT="${1:-$(ls -t 时间线索引版*.pdf 2>/dev/null | head -1)}"
if [ -z "$INPUT" ] || [ ! -f "$INPUT" ]; then
  echo "错误：找不到输入 PDF：${INPUT:-（无）}" >&2
  echo "请先运行 bash build.sh 生成 时间线索引版_<时间戳>.pdf" >&2
  exit 1
fi

BASE="关于东京大学中国留学生集体网暴指控的回应与事实核对_分发版"
TS="$(date +%Y%m%d_%H%M%S)"

downsample() {
  local dpi="$1"
  local out="${BASE}_${dpi}dpi_${TS}.pdf"
  gs -q -dNOPAUSE -dBATCH -dSAFER \
     -sDEVICE=pdfwrite \
     -dCompatibilityLevel=1.5 \
     -dPDFSETTINGS=/printer \
     -dDetectDuplicateImages=true \
     -dCompressFonts=true \
     -dSubsetFonts=true \
     -dDownsampleColorImages=true  -dColorImageResolution="$dpi"  -dColorImageDownsampleType=/Bicubic \
     -dDownsampleGrayImages=true   -dGrayImageResolution="$dpi"   -dGrayImageDownsampleType=/Bicubic \
     -dDownsampleMonoImages=true   -dMonoImageResolution="$dpi"   -dMonoImageDownsampleType=/Subsample \
     -sOutputFile="$out" \
     "$INPUT"
  echo "生成 -> $out  ($(du -h "$out" | cut -f1))"
}

# 需要哪个 DPI 就传参；不传参默认同时出 200 和 150
if [ -n "${2:-}" ]; then
  downsample "$2"
else
  downsample 200
  downsample 150
fi
