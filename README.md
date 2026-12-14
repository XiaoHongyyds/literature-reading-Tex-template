# 学术文献精读报告与阅读卡 · LaTeX 模板（v1.2）

一份面向**学术论文精读、组会文献汇报与知识库沉淀**的中文 LaTeX 模板套件（基于 `ctexart` + `XeLaTeX` + `BibTeX`）。

模板内置统一学术色卡（8 色定制方案）、结构化 `tcolorbox` 语义盒子、TikZ 流程图支持、GB/T 7714-2025 参考文献样式、Linux/Windows 跨平台字体自动适配与一键编译质检脚本，并配套**多篇文献阅读卡总索引模板**。

---

## 核心特性

- **标准化报告结构**：`单页封面（中英标题/摘要/关键词/AI 一句话总结/元数据表）→ 目录 → 术语表与数学记号 → 正文九大模块 → 附录（GB/T 7714-2025 参考文献）`。
- **强约束自动分页**：在 `common.tex` 中通过 LaTeX 底层钩子 `\AddToHook{cmd/section/before}{\ifSectionClearPage\clearpage\fi}` 强制每个 `\section` 独立起页并清空前节浮动体（避免 `ctexart` 静默忽略 `section/break` 的坑）；阅读卡索引 `index_template.tex` 中每张 `readcard` 自动 `\newpage` 独立成页。
- **正文内嵌英文原文对照**：提供 `quotebox` 语义盒子，在正文关键论述或核心结论下方直接贴出英文原文段落，兼顾可读性与溯源严谨性，避免冗余的全文机翻附录。
- **跨平台开箱即用**：通过 `\sys_if_platform_windows:TF` 自动在 Windows（`KaiTi`）与 Linux（`AR PL UKai CN` / Fandol）间无缝切换楷体，提供 `build.sh`（Linux/macOS）与 `build.ps1`（Windows PowerShell）一键三遍编译与日志质检脚本。
- **GB/T 7714-2025 参考文献**：集成 `natbib` + `gbt7714`（著者—序号制）+ `xurl` 长链接自动断行，支持 DOI 与预印本 URL clickable 跳转。

---

## 仓库文件说明

| 文件 | 作用 |
| :--- | :--- |
| `common.tex` | 共享导言区：A4 页边距、跨平台中英文字体、8 色色卡、8 类 `tcolorbox` 语义盒子、页眉页脚、自动章节分页钩子、GB/T 7714 参考文献、Python/伪代码样式与常用排版宏 |
| `main.tex` | 单篇精读文献报告主模板：完整排好全部模块，待填处以橙色 `\fillin{…}` 占位 |
| `index_template.tex` | 多篇文献阅读卡总索引模板：首页“文献索引总表” + 逐篇独立成页的 `readcard` 阅读卡（支持本地 PDF 快捷跳转） |
| `refs.bib` | GB/T 7714-2025 BibTeX 参考文献示例库 |
| `build.sh` | Linux / macOS 一键编译脚本（`xelatex → bibtex → xelatex ×2` + 错误/未定义引用/缺字/Overfull 溢出统计） |
| `build.ps1` | Windows PowerShell 一键编译脚本 |
| `精读文献报告格式.md` | 文献精读报告的模块规范与写作纲领（适合直接作为人工写作或 AI Agent 精读提示词约束） |
| `色卡.png` | 模板 8 色视觉规范参考图 |

---

## 快速开始

### 环境依赖

- TeX 发行版：**TeX Live 2022+**（推荐完整版，含 `xeCJK`、`ctex`、`tcolorbox`、`tikz`、`gbt7714`、`listings`、`xurl`）。
- 字体：
  - Linux：`AR PL UKai CN`（`fonts-arphic-ukai`）或系统 Fandol 字体，英文推荐 `Times New Roman` / `Liberation Serif`、`Courier New` / `Liberation Mono`。
  - Windows：系统自带宋体、楷体、Times New Roman、Courier New。

### 编译单篇精读报告

```bash
# Linux / macOS
chmod +x build.sh
./build.sh main.tex

# Windows PowerShell
.\build.ps1 main.tex
```

### 编译文献阅读卡总索引

```bash
xelatex -interaction=nonstopmode index_template.tex
xelatex -interaction=nonstopmode index_template.tex
```

---

## 视觉规范与语义盒子速查

### 1. 定制色卡（定义于 `common.tex`）

| 颜色名 | Hex | 语义用途 |
| :--- | :---: | :--- |
| `simnavy` | `#0B1766` | 藏蓝主色（标题横线、主强调、结论框） |
| `simink` | `#0A2227` | 墨青（章节标题与正文深色基调） |
| `simdeep` | `#00838F` | 深青（专有名词高亮、原文对照框、链接） |
| `simteal` | `#4BA38F` | 青绿（举例框边框与标题） |
| `simcyan` | `#00CAEB` | 亮青（封面 AI 总结标题条、辅助高光） |
| `simcream` | `#FAE8CD` | 米色（小结/推导/阅读卡柔和底色） |
| `simtan` | `#BB9C5D` | 棕金（数学推导注解框） |
| `simorange` | `#D9752B` | 橙色（易错点警示框、待填占位符） |

![模板色卡](色卡.png)

### 2. 版式盒子（`tcolorbox`）

| 环境名 | 语义用途 | 配色基调 |
| :--- | :--- | :--- |
| `aibox` | 封面“AI 一句话总结” | `simnavy` 深底白字 + `simcyan` 标题条 |
| `takebox` | 章节小结、三分钟速览、设计优势 | `simnavy` + `simcream` |
| `quotebox` | 正文关键论述下方的英文原文段落对照 | `simdeep` |
| `mathbox` | 数学推导步骤与手算验证注解 | `simtan` + `simcream` |
| `sample` | 具体实例与算例演示 | `simteal` + `simcyan` |
| `warnbox` | 易错点、复现陷阱与适用边界警示 | `simorange` |
| `codebox` | Python 实现或算法伪代码 | `simink` |
| `tsbox` | 译文/摘要对照（兼容保留） | `simdeep` |

### 3. 常用排版宏

- `\term{中文术语}`：深青色加粗，用于标记全文首次及后续出现的中文专有名词。
- `\enterm{English Term}`：深青色斜体，用于标记英文专有名词。
- `\key{核心判断}`：藏蓝色加粗，用于句内核心结论强调。
- `\mz`：斜体 *m/z*（质谱/化学分析高频符号）。
- `\figpoint{问题标签}{解析正文}`：用于“图片逐张精读”模块的标准化四问排版（画了什么 / 为什么这么画 / 怎么读 / 容易读错）。
- `\fillin{提示}` / `\fillinm{数学占位}`：模板待填占位符（正式成稿前应全部替换）。

---

## 版本演进

- **v1.2**：将章节自动换页由 `\ctexset{section/break}` 升级为底层钩子 `\AddToHook{cmd/section/before}`（并提供 `\SectionClearPagefalse` 开关），彻底修复 `ctexart` 下短节合页问题；新增多篇文献阅读卡总索引模板 `index_template.tex` 与 `.gitignore`。
- **v1.1**：修复 `simgray` / `sample` 颜色定义，新增 Linux/Windows 跨平台楷体回退与 `xurl` 长链接断行；引入 `quotebox` 替代全文机翻附录；新增 Linux 编译质检脚本 `build.sh`。
- **v1.0**：初始精读文献报告模板与 8 色学术色卡体系。
