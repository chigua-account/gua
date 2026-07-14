# 时间线索引版 — LaTeX 可编译打包

「关于东京大学中国留学生集体网暴指控的回应与事实核对 · 时间线索引版」的
**完整 LaTeX 源码包**，自带全部图片，克隆到任意电脑即可编译成 PDF。

> 🤖 **让 AI 助手直接帮你编译**：把本仓库交给 Claude Code / Cursor 等，参见 [AGENTS.md](AGENTS.md)，
> 里面有 macOS / Windows / Linux 的完整安装与编译步骤。

## 目录结构

```
.
├── 关于……_时间线索引版.tex      ← 主源文件（XeLaTeX）
├── assets/                        ← 全部图片（\graphicspath 指向这里）
├── build.sh                       ← 一键编译脚本
├── make_distribution.sh           ← 生成 200dpi / 150dpi 压缩分发版
├── 参考输出/
│   └── ……_分发版_200dpi.pdf      ← 已压缩好的成品，供对照
├── AGENTS.md                      ← 给 AI 助手的编译指南
└── README.md
```

## 快速开始

**依赖**：完整 TeX 发行版（含 `xelatex` 及 `ctex / xeCJK / fontspec` 等宏包）。
- macOS：`brew install --cask mactex`
- Windows：TeX Live 或 MiKTeX（+ Git Bash / WSL 以运行脚本）
- Linux：`sudo apt-get install texlive-full fonts-noto-cjk`

**编译**：
```bash
bash build.sh
```
用 `xelatex` 连跑两遍（保证目录/页码索引/超链接正确），产出 `时间线索引版_<时间戳>.pdf`（约 17MB，38 页；文件名带当前时间）。

> 必须用 **XeLaTeX**，不能用 pdfLaTeX（本文档用了 `fontspec` + 系统字体）。
> 手动编译、字体替换、Windows 无 bash 等情况，详见 [AGENTS.md](AGENTS.md)。

## 生成压缩分发版

```bash
bash make_distribution.sh          # 同时生成 200dpi 和 150dpi
```
**依赖**：Ghostscript（`brew install ghostscript`）。产出以时间戳命名的 `……_分发版_200dpi_<时间戳>.pdf` / `……_150dpi_<时间戳>.pdf`（约 3–5MB）。

## 字体说明（换电脑最容易踩的坑）

`.tex` 第 6–9 行指定：`Times New Roman`、`Songti SC`、`PingFang SC`、`Arial Unicode MS`。
其中后三个是 **macOS 系统字体**，Windows / Linux 上通常不存在，需替换为本机字体
（如 `SimSun` / `Microsoft YaHei`，或安装思源字体 `Noto Serif/Sans CJK SC`）。
具体替换代码见 [AGENTS.md 第 2 节](AGENTS.md)。

## 每次编译生成不同的 PDF

`build.sh` 每次会生成随机 `BuildID` 写入 PDF 元数据，因此**每次输出的文件哈希都不同**，
不影响任何可见排版。需要复现固定输出时：`BUILD_ID=固定值 bash build.sh`。
同时，**输出文件名都以当前时间戳命名**（如 `时间线索引版_20260714_224122.pdf`），每次生成的文件名也不同、不会互相覆盖。

## 常见问题

- **报错缺字体**：非 macOS 机器，按 [AGENTS.md](AGENTS.md) 替换 `.tex` 第 7–9 行字体。
- **报错缺宏包**：`tlmgr install <包名>`（MiKTeX 会自动装）。
- **首次编译目录/页码不对**：需跑两遍，`build.sh` 已处理。
- **图片不显示**：确认 `assets/` 与 `.tex` 同目录。
