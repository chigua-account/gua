# AGENTS.md — 让 AI 助手自动编译本项目

本文件写给**接手本仓库的 AI 编程助手**（Claude Code / Cursor / Copilot Agent 等）。
按下面的步骤执行，即可在 **macOS / Windows / Linux** 上把项目编译成 PDF。

---

## 0. 这个项目是什么

- 一份用 **XeLaTeX** 排版的中文文档。
- 主源文件：`关于东京大学中国留学生集体网暴指控的回应与事实核对_时间线索引版.tex`
- 所有图片在 `assets/`，`.tex` 通过 `\graphicspath{{assets/}}` 引用。
- 一键脚本：`build.sh`（编译）、`make_distribution.sh`（压缩分发版）。
- 产出：`时间线索引版_<时间戳>.pdf`（约 17MB，38 页；文件名带当前时间，如 `时间线索引版_20260714_224122.pdf`）。

> **关键约束：必须用 `xelatex`，不能用 `pdflatex`。**
> 文档用了 `fontspec` + 系统字体 + `xeCJK`，只有 XeLaTeX 能正确处理。

---

## 1. 依赖安装

### 需要的东西
1. 一套完整 TeX 发行版，含 `xelatex` 及宏包 `ctex / xeCJK / fontspec / hyperref / booktabs / longtable / needspace / setspace / xeCJKfntef / ulem / fancyhdr / geometry / array / xcolor`。
2. 中文与符号字体（见第 2 节）。
3. （可选）`ghostscript`，仅生成压缩分发版时需要。

### macOS
```bash
brew install --cask mactex        # 完整 MacTeX，已含 xelatex 与全部宏包
brew install ghostscript          # 可选：分发版压缩
```
装完可能需要重开终端，或 `eval "$(/usr/libexec/path_helper)"`，确保 `xelatex` 在 PATH 里。

### Windows
1. 安装 **TeX Live**（https://tug.org/texlive/ ，选完整安装）或 **MiKTeX**（https://miktex.org/ ，缺宏包会自动补装）。
2. 可选安装 Ghostscript（https://ghostscript.com/releases/gsdnld.html ）。
3. **运行脚本需要 bash**：装 **Git for Windows**（自带 Git Bash）或 **WSL**。
   - 没有 bash 也行，见第 3 节「手动编译」。

### Linux
```bash
sudo apt-get install texlive-full ghostscript fonts-noto-cjk   # Debian/Ubuntu
# 或最小集: texlive-xetex texlive-lang-chinese texlive-fonts-recommended
```

### 验证安装
```bash
xelatex --version        # 能打印版本即可
kpsewhich ctexart.cls    # 有输出即宏包就绪
```

---

## 2. 字体（换电脑最容易踩的坑）

`.tex` 第 6–9 行指定了这些字体：

| 用途 | 字体 | 来源 |
|---|---|---|
| 英文正文 | `Times New Roman` | Win/Mac 自带；Linux 需 msttcorefonts |
| 中文衬线（正文） | `Songti SC` | **仅 macOS 自带** |
| 中文黑体（标题） | `PingFang SC` | **仅 macOS 自带** |
| 符号 ①②✓ 等 | `Arial Unicode MS` | macOS 自带 |

**如果不是 macOS**，`Songti SC / PingFang SC / Arial Unicode MS` 通常不存在，编译会报「找不到字体 / cannot find font」。此时**改 `.tex` 第 7–9 行**为本机已装字体：

**Windows（用系统自带字体）：**
```latex
\setCJKmainfont{SimSun}
\setCJKsansfont{Microsoft YaHei}
\newfontfamily\CJKsymbolfont{Microsoft YaHei}
```

**跨平台（先装思源字体 Noto CJK，再用）：**
```latex
\setCJKmainfont{Noto Serif CJK SC}
\setCJKsansfont{Noto Sans CJK SC}
\newfontfamily\CJKsymbolfont{Noto Sans CJK SC}
```

> 换字体只影响字形与个别换行位置，不改变文字内容。
> `\CJKsymbolfont` 必须选一个含 ①②③✓ 等符号的字体（YaHei / Noto Sans CJK 都可以）。

**给 AI 助手的建议流程**：编译前先探测字体是否存在，缺失就自动替换：
```bash
# macOS/Linux 探测（有 fontconfig 时）
fc-list | grep -i "Songti SC" || echo "缺 Songti SC，需替换字体"
```
Windows 可查 `C:\Windows\Fonts`。若目标机非 mac，直接改用上面的替代方案再编译。

---

## 3. 编译

### 方式 A：一键脚本（推荐，需 bash）
```bash
bash build.sh
```
脚本做两件事：① 生成随机 `BuildID` 注入 PDF 元数据（保证每次输出 hash 不同，见第 5 节）；② 用 `xelatex` **连跑两遍**（第一遍建目录/页码索引，第二遍填正确）。
产出以当前时间戳命名的 `时间线索引版_<时间戳>.pdf`（如 `时间线索引版_20260714_224122.pdf`）。

### 方式 B：手动编译（Windows 无 bash 时）
在项目根目录，用 **同一个** BuildID 跑两遍（`时间线索引版` 是输出文件名）：
```bat
xelatex -interaction=nonstopmode -halt-on-error -jobname=时间线索引版 "\def\BuildID{manual001}\input{关于东京大学中国留学生集体网暴指控的回应与事实核对_时间线索引版.tex}"
xelatex -interaction=nonstopmode -halt-on-error -jobname=时间线索引版 "\def\BuildID{manual001}\input{关于东京大学中国留学生集体网暴指控的回应与事实核对_时间线索引版.tex}"
```
> 不关心 hash 就直接 `xelatex 关于……_时间线索引版.tex`（也跑两遍），`\BuildID` 会自动回退为 `local`，不会报错。

### 方式 C：latexmk（自动跑够遍数）
```bash
latexmk -xelatex -jobname=时间线索引版 关于东京大学中国留学生集体网暴指控的回应与事实核对_时间线索引版.tex
```

---

## 4. 生成压缩分发版（可选，需 Ghostscript）
清晰版约 17MB，用 Ghostscript 下采样可压到 3–5MB：
```bash
bash make_distribution.sh                 # 自动取最新的 时间线索引版_*.pdf，出 200dpi + 150dpi
bash make_distribution.sh 某个.pdf 200    # 指定输入，只出 200dpi
```
产出以时间戳命名的 `关于……_分发版_200dpi_<时间戳>.pdf`、`……_150dpi_<时间戳>.pdf`。
（先跑过 `build.sh` 得到 `时间线索引版_<时间戳>.pdf` 才能压；不传参会自动取最新一个。）

---

## 5. 关于「每次编译 hash 都不同」

`build.sh` 每次生成随机 `BuildID`（UUID），通过 `\def\BuildID{...}` 传给 XeLaTeX，写入 PDF 的
`/Keywords` 元数据。因此**每次输出的 PDF 内容与哈希都不同**，不影响任何可见排版。
- 想复现某个固定输出：`BUILD_ID=你的固定值 bash build.sh`
- 相同 `BUILD_ID` → 相同内容（同一秒内也能复现）。

---

## 6. 常见问题排查

| 现象 | 原因 / 处理 |
|---|---|
| `cannot find font "Songti SC"` 等 | 非 mac 机器，按第 2 节替换字体 |
| 报缺宏包 | TeX Live：`tlmgr install <包名>`；MiKTeX 会自动装 |
| 目录/页码/索引不对 | 只跑了一遍，需跑两遍（`build.sh` 已处理） |
| 图片不显示 | 确认 `assets/` 与 `.tex` 同目录，`\graphicspath{{assets/}}` |
| 用 `pdflatex` 报一堆错 | **必须用 xelatex**，见顶部约束 |
| 图片在 macOS「预览」里空白、浏览器正常 | PNG 带 alpha 通道生成了 PDF SMask；把图压平为 RGB 白底即可（本仓库图片已全部压平） |

---

## 7. 给 AI 助手的一句话总结

> 安装 TeX Live/MacTeX（含 xelatex 与 ctex/xeCJK）→ 若非 macOS 则按第 2 节替换 `.tex` 第 7–9 行字体 →
> 运行 `bash build.sh`（或方式 B 手动跑两遍 xelatex）→ 得到 `时间线索引版_<时间戳>.pdf`。
