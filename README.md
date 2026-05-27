# md-to-pdf

> Batch convert Markdown files to PDF — with first-class WebP image support.
>
> 批量将 Markdown 文件转换为 PDF，原生支持 WebP 图片。

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Platform: macOS | Linux](https://img.shields.io/badge/platform-macOS%20%7C%20Linux-lightgrey)]()

[English](#english) | [中文](#中文)

---

## English

### Why?

Pandoc is great for Markdown-to-PDF conversion — until you hit **WebP images**. Pandoc's native PDF engines (LaTeX, wkhtmltopdf) choke on WebP, leaving your image-heavy documents broken.

**md-to-pdf** solves this with a two-stage pipeline:
1. **Pandoc** converts `.md` → `.html` (preserving relative image paths)
2. **Chrome headless** renders `.html` → `.pdf` (native WebP support)

No WebP conversion needed. No broken images. Just works.

### Installation

```bash
# One command to install all dependencies (pandoc + Chrome/Chromium)
bash install.sh
```

The installer auto-detects your OS and package manager:

| OS | pandoc | Browser |
|----|--------|---------|
| **macOS** | Homebrew | Google Chrome |
| **Ubuntu/Debian** | apt | Chromium |
| **Fedora/RHEL** | dnf | Chromium |
| **Arch** | pacman | Chromium |

If you already have pandoc and Chrome, skip to Quick Start.

### Quick Start

```bash
# Convert all .md files in a directory to PDF
bash batch_convert.sh /path/to/markdown/files

# Output to a custom directory
bash batch_convert.sh /path/to/markdown/files /path/to/output
```

PDFs are saved to `<source-dir>/pdf/` by default. Existing PDFs are skipped (safe for incremental runs).

### Requirements

- **pandoc** ≥ 2.0
- **Google Chrome** or **Chromium** (any recent version with headless support)
- Bash ≥ 4.0

### Features

- **WebP-native**: Chrome headless renders WebP images natively — no pre-conversion
- **Incremental**: Skips files with existing PDFs, safe to re-run
- **Large file support**: Handles 100+ image documents (produces 50-100MB PDFs)
- **Unicode-ready**: Full support for Chinese/Japanese/Korean filenames and content
- **Cross-platform**: macOS and Linux, auto-detects Chrome/Chromium

### How It Works

```
┌──────────┐    pandoc     ┌──────────┐   Chrome     ┌──────────┐
│  .md     │ ───────────→ │  .html   │ ──────────→ │  .pdf    │
│ (WebP)   │               │ (interim)│  headless    │ (final)  │
└──────────┘               └──────────┘              └──────────┘
```

1. Pandoc reads the `.md` file and produces a self-contained `.html` file with `<img>` tags
2. Chrome headless loads the `.html` (resolving relative image paths) and prints to `.pdf`
3. The intermediate `.html` is cleaned up

### Use Cases

- Converting exported Obsidian/Notion notes with embedded WebP screenshots
- Archiving image-heavy documentation as searchable PDFs
- Batch processing course materials, slide decks, or tutorial pages
- Replacing disk-heavy `.md` + `assets/` directories with compact PDFs

### Example

```bash
$ ls notes/
  tutorial-01.md
  tutorial-02.md
  assets/
    tutorial-01_01.webp
    tutorial-01_02.webp
    tutorial-02_01.webp

$ bash batch_convert.sh notes/
  [1] tutorial-01 ...
      [OK] tutorial-01.pdf (12M)
  [2] tutorial-02 ...
      [OK] tutorial-02.pdf (8.4M)

  ===== Summary =====
  Total  : 2
  Success: 2
  Failed : 0

$ ls notes/pdf/
  tutorial-01.pdf
  tutorial-02.pdf
```

### Documentation

- [Usage Guide](docs/usage.md) — Detailed options and troubleshooting
- [Examples](examples/README.md) — Real-world conversion scenarios
- [Changelog](CHANGELOG.md) — Version history

### Contributing

Bug reports and feature requests are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

### License

MIT — see [LICENSE](LICENSE) for details.

### Related

- [Pandoc](https://pandoc.org/) — Universal document converter
- [Chrome DevTools Protocol](https://chromedevtools.github.io/devtools-protocol/) — Headless browser API
- [Typora](https://typora.io/) — Markdown editor with native WebP export (GUI only)

---

## 中文

### 为什么选 md-to-pdf？

Pandoc 在 Markdown 转 PDF 方面很出色——直到你遇到 **WebP 图片**。Pandoc 自带的 PDF 引擎（LaTeX、wkhtmltopdf）无法渲染 WebP，大量图片文档直接"挂掉"。

**md-to-pdf** 用两阶段管道解决这个问题：
1. **Pandoc** 将 `.md` → `.html`（保留相对路径图片引用）
2. **Chrome headless** 将 `.html` → `.pdf`（原生支持 WebP）

无需转换图片格式，无需手动处理，开箱即用。

### 安装

```bash
# 一键安装所有依赖（pandoc + Chrome/Chromium）
bash install.sh
```

安装器自动检测操作系统和包管理器：

| 操作系统 | pandoc | 浏览器 |
|---------|--------|--------|
| **macOS** | Homebrew | Google Chrome |
| **Ubuntu/Debian** | apt | Chromium |
| **Fedora/RHEL** | dnf | Chromium |
| **Arch** | pacman | Chromium |

如果已安装 pandoc 和 Chrome，可直接跳到快速开始。

### 快速开始

```bash
# 将目录下所有 .md 文件转为 PDF
bash batch_convert.sh /path/to/markdown/files

# 指定输出目录
bash batch_convert.sh /path/to/markdown/files /path/to/output
```

PDF 默认输出到 `<源目录>/pdf/`。已存在的 PDF 会被跳过（增量安全，可重复运行）。

### 环境要求

- **pandoc** ≥ 2.0
- **Google Chrome** 或 **Chromium**（任意支持 headless 的新版本）
- Bash ≥ 4.0

### 特性

- **WebP 原生支持**：Chrome headless 原生渲染 WebP，无需提前转换格式
- **增量转换**：已存在的 PDF 自动跳过，中断后可安全重跑
- **大文件支持**：可处理 100+ 图片的文档（生成 50-100MB 的 PDF）
- **Unicode 就绪**：完整支持中文/日文/韩文文件名和内容
- **跨平台**：macOS 和 Linux，自动检测 Chrome/Chromium

### 工作原理

```
┌──────────┐    pandoc     ┌──────────┐   Chrome     ┌──────────┐
│  .md     │ ───────────→ │  .html   │ ──────────→ │  .pdf    │
│ (WebP)   │               │ (中间文件)│  headless    │ (最终输出)│
└──────────┘               └──────────┘              └──────────┘
```

1. Pandoc 读取 `.md` 文件，生成包含 `<img>` 标签的自包含 `.html` 文件
2. Chrome headless 加载 `.html`（解析相对路径图片），打印输出 `.pdf`
3. 清理中间 `.html` 文件

### 使用场景

- 将包含 WebP 截图的 Obsidian/Notion 导出笔记转为 PDF
- 将大量图片文档归档为可搜索的 PDF
- 批量处理课程讲义、幻灯片、教程页面
- 用紧凑的 PDF 替代体积庞大的 `.md` + `assets/` 目录

### 示例

```bash
$ ls notes/
  tutorial-01.md
  tutorial-02.md
  assets/
    tutorial-01_01.webp
    tutorial-01_02.webp
    tutorial-02_01.webp

$ bash batch_convert.sh notes/
  [1] tutorial-01 ...
      [OK] tutorial-01.pdf (12M)
  [2] tutorial-02 ...
      [OK] tutorial-02.pdf (8.4M)

  ===== 完成 =====
  总数: 2
  成功: 2
  失败: 0

$ ls notes/pdf/
  tutorial-01.pdf
  tutorial-02.pdf
```

### 文档

- [使用指南](docs/usage.md) — 详细参数与排错
- [示例](examples/README.md) — 真实场景转换案例
- [更新日志](CHANGELOG.md) — 版本历史

### 贡献

欢迎提交 Bug 报告和功能建议。详见 [CONTRIBUTING.md](CONTRIBUTING.md)。

### 许可证

MIT — 详见 [LICENSE](LICENSE)。

### 相关项目

- [Pandoc](https://pandoc.org/) — 通用文档转换器
- [Chrome DevTools Protocol](https://chromedevtools.github.io/devtools-protocol/) — 无头浏览器 API
- [Typora](https://typora.io/) — 原生支持 WebP 导出的 Markdown 编辑器（仅 GUI）
