# 华中科技大学学位论文 LaTeX 模板

一套用于华中科技大学博士学位论文的 LaTeX 模板，基于 `ctexbook`，使用 **XeLaTeX** 编译、**biblatex + Biber** 生成参考文献。模板提供两种前置页方案：

1. **Word 标准前置页（推荐）**：使用学校 Word 参考模板的前 4 页（中文封面、答辩委员会、英文封面、独创性声明与版权使用授权书），填写后导出 PDF，再用脚本与 LaTeX 正文合并；
2. **纯 LaTeX 前置页**：由 `main.tex` 直接生成封面与声明，便于本地预览和 Overleaf 使用。

**项目地址**：<https://github.com/lijing1553/hust-thesis-template> · **发布包**：<https://github.com/lijing1553/hust-thesis-template/releases>

> **关于示例内容**：本模板不包含任何真实论文的正文、摘要、致谢、作者信息、导师信息、学号、项目编号或成果清单。所有章节文字、数据和参考文献均为占位示例，仅用于演示排版效果。`preview.pdf` 由 Word 前置页与占位正文合并生成。`frontmatter/frontmatter.docx` 取自学校空白 Word 参考模板的前 4 页，并已清理作者、最后修改者、公司等文档元数据。

![封面预览](preview.png)

## 模板特性

- 提供标准 Word 前置页模板 `frontmatter/frontmatter.docx`，取自学校官方 Word 参考模板的前 4 页，未填入任何真实信息；
- 提供前置页 Word → PDF 导出脚本 `scripts/export_frontmatter.ps1`（Windows + Word）；
- 提供合并脚本 `scripts/merge_pdf.py`，可把 Word 前置页与 LaTeX 正文合并，保留并修正内部链接、外部链接与 PDF 书签；
- A4 页面，页边距与正文区域按学校论文模板的常用参数设置；
- 自动探测字体环境：Windows 下优先使用宋体、黑体、楷体、华文楷体与 Times New Roman，Linux/Overleaf 下回退到 Fandol 与 TeX Gyre Termes；
- 红色双线页眉、页码页脚、1.5 倍行距、中文首行缩进 2 字符；
- 三级标题（章、节、小节）与目录排版，支持章首页单独样式；
- 图表题注、三线表、TikZ 插图与 `algorithm2e` 算法环境；
- 公式按“章.序号”编号，图表与公式支持交叉引用；
- 按 GB/T 7714 风格定制的 biblatex 参考文献格式，覆盖常见文献类型，正文引用为上标方括号序号；
- 支持中英文摘要、关键词、致谢、参考文献与附录；
- 附录示例覆盖成果清单、成果与论文章节关系网格表、科研项目与中英文缩写表，其中关系表按学校 Word 模板使用五列网格表且不显示表题；
- 目录样式可在 `toc_style_*.tex` 之间切换。

## 快速开始

### 1. 环境要求

- 近期版本的 **TeX Live**（建议 2022 及以上；本模板在 TeX Live 2025 上测试）；
- **XeLaTeX**；
- **Biber**（TeX Live 自带）；
- **Python 3** 与 **PyMuPDF**（仅合并 PDF 时需要）：`pip install pymupdf`；
- **Microsoft Word**（仅导出 Word 前置页时需要；也可以手动在 Word 中导出 PDF）；
- 中文字体：
  - Windows：宋体（SimSun）、黑体（SimHei）、楷体（KaiTi）、华文楷体（STKaiti）；
  - Linux / Overleaf：通常已自带 Fandol 字库，无需额外安装。

### 2. 方案 A：Word 标准前置页（推荐）

标准前置页位于 `frontmatter/frontmatter.docx`，共 4 页：

1. 中文封面；
2. 答辩委员会；
3. 英文封面；
4. 独创性声明与学位论文版权使用授权书。

操作流程：

1. **填写 Word 前置页**：打开 `frontmatter/frontmatter.docx`，在占位处填写分类号、学号、论文题目、学位申请人、学科专业、指导教师、答辩日期以及英文封面信息。不要在此文件中写入正文。
2. **导出前置页 PDF**：在 Windows 下可运行：

   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\export_frontmatter.ps1
   ```

   脚本默认读取 `frontmatter/frontmatter.docx`，输出 `frontmatter/frontmatter.pdf`。也可以在 Word 中手动选择“文件 → 导出 → 创建 PDF”，但请确认只导出前置页（4 页）。

3. **编译正文**：

   ```bash
   latexmk -xelatex -synctex=1 -interaction=nonstopmode -file-line-error main_word.tex
   ```

   `main_word.tex` 会跳过 `main.tex` 中的 LaTeX 封面与声明，只从中文摘要“I”开始编译，输出 `main_word.pdf`。
   也可以手动按顺序编译：

   ```bash
   xelatex main_word.tex
   biber main_word
   xelatex main_word.tex
   xelatex main_word.tex
   ```

4. **合并前置页与正文**：

   ```bash
   python scripts/merge_pdf.py
   ```

   默认输出 `output/thesis.pdf`。合并脚本会把 4 页 Word 前置页放在正文前面，并把正文中所有内部链接、外部链接和 PDF 书签的目标页统一平移，保证目录、交叉引用和参考文献链接仍然可用。

5. 打开 `output/thesis.pdf` 检查最终效果。

> `main_word.pdf` 是合并前的中间产物，不要直接作为最终提交文件。
> Word 前置页本身不显示页码；正文从中文摘要的罗马数字 I 开始。因此合并后的前置页不占正文页码，`output/thesis.pdf` 的页码从正文开始计数。

### 3. 方案 B：纯 LaTeX 前置页

如果希望完全用 LaTeX 生成封面和声明（例如在 Overleaf 中预览，或暂时不使用 Word 前置页）：

```bash
latexmk -xelatex -synctex=1 -interaction=nonstopmode -file-line-error main.tex
```

输出 `main.pdf`，包含 LaTeX 版中文封面、英文封面、独创性声明与版权使用授权书。版式与学校 Word 模板接近，但不是官方 Word 模板的逐字复刻。

此时如果仍想使用 Word 前置页，也可以把 `main.pdf` 交给合并脚本，并用 `--body-skip 4` 跳过 LaTeX 自带的 4 页前置页：

```bash
python scripts/merge_pdf.py --body main.pdf --body-skip 4
```

### 4. Overleaf

纯 LaTeX 模式可以直接在 Overleaf 中编译。也可以使用一键导入链接（导入的是纯 LaTeX 模式，Word 前置页的导出与合并需在本地完成）：

[Open in Overleaf](https://www.overleaf.com/docs?snip_uri=https://github.com/lijing1553/hust-thesis-template/releases/latest/download/hust-thesis-template-overleaf.zip)

也可以从 [Releases](https://github.com/lijing1553/hust-thesis-template/releases) 下载 `hust-thesis-template-overleaf.zip`。该压缩包已把 `main.tex` 放在根目录，方便 Overleaf 直接识别。

手动导入：

1. 将整个模板目录打包为 zip，在 Overleaf 中选择 **New Project → Upload Project**；
2. 在菜单 **Menu → Compiler** 中选择 **XeLaTeX**；
3. 确认 Main document 为 `main.tex`，点击 **Recompile**；
4. Overleaf 会自动调用 Biber，无需额外配置。

Overleaf 使用 Fandol 字库，字宽与 Windows 下的宋体略有差异，因此断行位置和总页数可能与本地编译结果不同，属于正常现象。

如果要使用 Word 前置页，建议在本地完成 Word 导出与 PDF 合并；也可以把 `main_word.tex` 作为 Overleaf 的 Main document 编译正文，下载 `main_word.pdf` 后再在本地合并。

### 5. 清理

```bash
latexmk -C main.tex
latexmk -C main_word.tex
```

`output/` 目录中的合并结果不会被 `latexmk -C` 自动删除。

## 目录结构

```text
hust-thesis-template/
├── main.tex                  # 默认入口：含 LaTeX 封面/声明、摘要、目录、正文与附录
├── main_word.tex             # Word 前置页入口：跳过 LaTeX 封面，只编译摘要及之后内容
├── hust_thesis.cls           # 模板类：版式、字体、页眉页脚、参考文献配置
├── toc_style_a.tex           # 目录样式 A（默认）
├── toc_style_b.tex           # 目录样式 B（章标题带“第N章”）
├── toc_style_orig.tex        # 目录样式 C（原版样式）
├── references.bib            # 参考文献数据库（覆盖 10 类常见文献的虚构示例）
├── hust_logo.png             # 纯 LaTeX 封面使用的学校字标
├── chapter/
│   ├── chapter1_intro.tex    # 第 1 章（含排版元素示例）
│   ├── chapter2_example.tex  # 第 2 章（占位示例）
│   ├── chapter3_example.tex  # 第 3 章（占位示例）
│   ├── chapter4_example.tex  # 第 4 章（占位示例）
│   └── chapter5_conclusion.tex  # 第 5 章（占位示例）
├── frontmatter/
│   ├── frontmatter.docx      # 标准 Word 前置页（中文封面/答辩委员会/英文封面/声明与授权书）
│   └── frontmatter.pdf       # 由 frontmatter.docx 导出的 4 页前置页 PDF
├── scripts/
│   ├── merge_pdf.py          # 合并前置页与正文，保留链接与书签
│   └── export_frontmatter.ps1 # Windows + Word COM 的前置页导出脚本
├── output/                   # 合并结果目录（运行 merge_pdf.py 后生成）
├── preview.pdf               # Word 前置页 + 占位正文的合并预览
├── preview.png               # 封面预览图
├── .latexmkrc                # 让 latexmk 默认使用 XeLaTeX
├── .gitignore                # 忽略编译产物与中间文件
├── LICENSE
└── README.md
```

## 修改为你的论文

### 1. Word 前置页

推荐直接修改 `frontmatter/frontmatter.docx`：

- **中文封面**：填写分类号、学号、学校代码、密级、论文题目、学位申请人、学科专业、指导教师、答辩日期；
- **答辩委员会**：填写主席、委员的姓名、职称、单位；
- **英文封面**：填写英文题目、Ph.D. Candidate、Major、Supervisor 以及日期；
- **独创性声明与授权书**：填写签名和日期。

修改后必须重新导出 `frontmatter/frontmatter.pdf`，再运行一次合并脚本。

如果学校发布了新的 Word 参考模板，请用新模板的前 4 页替换 `frontmatter/frontmatter.docx`，并重新导出 PDF。`frontmatter.docx` 目前只包含学校参考模板的前 4 页，之后的摘要、目录和正文全部由 LaTeX 生成。

### 2. LaTeX 封面（仅方案 B 需要）

在 `main.tex` 顶部的“论文信息”区域填写：

```latex
\newcommand{\thesistitlecn}{学位论文中文题目}
\newcommand{\thesistitleen}{English Title of the Dissertation}
\newcommand{\candidatecn}{姓名}
\newcommand{\candidateen}{Firstname Lastname}
\newcommand{\majorcn}{学科专业名称}
\newcommand{\majoren}{Major Name}
\newcommand{\supervisorcn}{导师姓名\quad 教授}
\newcommand{\supervisoren}{Prof.~Supervisor Name}
\newcommand{\defensedate}{20XX 年 XX 月}
\newcommand{\defensedateen}{Month, 20XX}
```

这些宏只用于 LaTeX 版封面；使用 Word 前置页时，请在 `frontmatter/frontmatter.docx` 中填写。

如需调整页眉文字，可在导言区使用：

```latex
\renewcommand{\hustheadertext}{华中科技大学硕士学位论文}
```

### 3. 摘要与正文章节

- 中英文摘要位于 `main.tex` 的 `cnabstract` 和 `enabstract` 环境中，删除占位文字后替换为论文摘要；
- 直接替换 `chapter/` 下的 `.tex` 文件；
- 如需增加或删除章节，请同步修改 `main.tex` 中 `\input{chapter/...}` 的顺序；
- 章节文件只写正文，不要重复设置页面参数；如需新增宏包，建议在 `main.tex` 导言区统一添加；
- 章节文件中的图表、公式和算法标签要保证唯一，正文中使用 `\cref{}` / `\ref{}` / `\eqref{}` 引用。

### 4. 参考文献

将条目写入 `references.bib`，正文用 `\cite{...}` 引用。模板默认采用数字顺序编码制；如需修改样式，可在 `hust_thesis.cls` 的 biblatex 配置中调整。

`references.bib` 中提供了以下常见文献类型的虚构示例：`@article`（期刊论文）、`@inproceedings`（会议论文）、`@book`（专著）、`@inbook`（书中章节）、`@incollection`（文集章节）、`@phdthesis`（博士学位论文）、`@mastersthesis`（硕士学位论文）、`@techreport`（技术报告）、`@misc`（电子资源）和 `@manual`（手册）。第 1 章已引用全部示例，因此编译后的参考文献页可以一次检查各类条目的排版格式；正式写作时请删除或替换这些条目。

其中 `@inbook` 与 `@incollection` 已按“题名[M]//编者. 书名. 出版地: 出版者, 出版年: 页码”的析出文献格式配置；`@phdthesis` / `@mastersthesis` 与 `@techreport` 分别等价于 biblatex 的 `@thesis` 与 `@report`。如需增加专利、标准、数据集等类型，可在 `hust_thesis.cls` 中补充相应的 `\DeclareFieldFormat` 与 `\DeclareBibliographyDriver`。

### 5. 附录与后置部分

- 致谢在 `main.tex` 的 `\chapter*{致 谢}` 处；
- 附录示例位于 `main.tex` 的 `\appendix` 之后，已按学校 Word 参考模板给出四类常见附录：
  1. 攻读学位期间取得的研究成果（含“发表与接收论文”与“其他合作论文”两个小节）；
  2. 公开发表的学术成果与博士学位论文的关系（五列网格表，与 Word 模板一致，不显示表题）；
  3. 攻读学位期间参加的科研项目；
  4. 中英文缩写对照表（两列无边框，按缩写字母序排列，无表头）。
- 答辩委员会决议通常由答辩委员会提供，模板未预置；如需加入，可在 `\appendix` 后增加 `\chapter{答辩委员会决议}`；
- 如果不需要某一附录，删除对应的 `\chapter{...}` 及其内容即可。

### 6. 目录样式

在 `hust_thesis.cls` 中找到：

```latex
\input{toc_style_a}%
```

可改为 `\input{toc_style_b}` 或 `\input{toc_style_orig}` 切换目录样式。切换后需重新编译以更新目录。

### 7. 字体说明

`hust_thesis.cls` 会检测系统中是否存在 `SimSun`：

- **Windows**：检测到宋体后使用宋体、黑体、楷体、华文楷体与 Times New Roman；
- **Linux / Overleaf**：未检测到宋体时使用 Fandol 宋/黑/楷与 TeX Gyre Termes。

如果需要在 Linux/Overleaf 上获得与本地 Windows 完全一致的排版，可将相应字体文件上传到项目中并在导言区用 `fontspec` 重新声明。注意 Windows 系统字体的授权问题，请勿将商业字体随开源仓库公开分发。

## 合并脚本说明

`scripts/merge_pdf.py` 将前置页 PDF 放在正文 PDF 前面，并处理页码偏移：

- 保留正文中的内部跳转链接（目录、交叉引用、文献引用等）；
- 保留外部 URL 链接；
- 保留并平移 PDF 书签大纲；
- 前置页中的链接与书签也会保留（如果有）。

默认参数：

| 参数 | 默认值 | 说明 |
|------|--------|------|
| `--front` | `frontmatter/frontmatter.pdf` | Word 前置页 PDF |
| `--body` | `main_word.pdf` | LaTeX 正文 PDF |
| `--output` | `output/thesis.pdf` | 合并结果 |
| `--front-pages` | 全部页面 | 只使用前置页 PDF 的前 N 页 |
| `--body-skip` | `0` | 跳过正文 PDF 开头 N 页 |

常用示例：

```bash
# 默认：4 页 Word 前置页 + main_word.pdf
python scripts/merge_pdf.py

# 如果前置页 PDF 是从完整官方 Word 模板导出的 31 页文件，只取前 4 页
python scripts/merge_pdf.py --front-pages 4

# 如果正文是已包含 LaTeX 封面的 main.pdf，跳过其前 4 页
python scripts/merge_pdf.py --body main.pdf --body-skip 4

# 指定输入输出
python scripts/merge_pdf.py \
  --front frontmatter/frontmatter.pdf \
  --body main_word.pdf \
  --output output/thesis.pdf
```

运行成功后会输出类似信息：

```text
合并完成：前置页 4 页 + 正文 15 页 = 19 页
输出：.../output/thesis.pdf
保留链接 46 个，书签 25 条
```

如果提示缺少 `fitz`，请安装 PyMuPDF：

```bash
pip install pymupdf
```

## Word 前置页导出脚本

`scripts/export_frontmatter.ps1` 适用于 Windows + Microsoft Word：

```powershell
powershell -ExecutionPolicy Bypass -File scripts\export_frontmatter.ps1
```

也可以在模板根目录之外运行，或指定文件：

```powershell
powershell -ExecutionPolicy Bypass -File scripts\export_frontmatter.ps1 `
  -Docx frontmatter\frontmatter.docx -Pdf frontmatter\frontmatter.pdf
```

该脚本会调用 Word COM，将 `frontmatter.docx` 导出为 PDF。脚本不会保存 Word 文档，也不会修改其内容。若本机没有 Word，请在另一台装有 Word 的机器上导出，或将 `frontmatter.docx` 上传到支持 Word 导出的环境后再获取 PDF。

## 注意事项

1. **编译引擎**：必须使用 XeLaTeX。中文字体、`fontspec` 与 `xeCJK` 均依赖它。
2. **参考文献**：使用 Biber，不要使用 BibTeX。
3. **章节引入方式**：模板使用 `\input` 引入章节，以避免 Windows 下 `\include` 产生的文件锁问题。如果改为 `\include`，请自行处理相应目录与文件锁。
4. **占位内容**：首次使用时请全文搜索并删除“示例”“占位”“本模板”等提示文字，避免误提交。
5. **不要使用 Markdown 记号**：`.tex` 文件中的加粗应使用 `\textbf{}`，列表使用 `enumerate` / `itemize`，不要写 `**`、`#`、反引号代码块等。
6. **空白页与浮动体**：模板对浮动体参数做了统一设置；如果插入超大图表，可使用 `[H]` 精确放置，或适当调整图片尺寸。
7. **重复编译**：首次编译需要 XeLaTeX → Biber → XeLaTeX（至少两次），以生成目录、交叉引用和参考文献。
8. **Word 前置页与正文同步**：修改 `frontmatter.docx` 后必须重新导出 `frontmatter.pdf` 并重新合并，否则最终 PDF 仍会使用旧前置页。
9. **页数变化**：如果替换了 Word 模板或增删了前置页，合并脚本会按实际前置页页数自动平移链接；如果只取部分页，可使用 `--front-pages`。
10. **官方规范**：本模板为个人整理的格式模板，并非学校官方发布。提交前请以研究生院与学院的最新学位论文规范为准，必要时向答辩秘书确认。
11. **公开仓库前**：请确认目录中不含任何真实论文内容、个人信息、未公开数据或受限字体。如果模板来自个人的学位论文仓库，建议单独建立新仓库发布，避免连同真实论文的提交历史一起公开。

## 许可证

除以下例外，本模板的 LaTeX 源码与文档采用 [MIT License](LICENSE)。

- 封面上的“华中科技大学”字标（`hust_logo.png`）及学校名称等标识，其权利归华中科技大学所有，仅用于本模板的格式演示，不在 MIT 许可范围内；
- `frontmatter/frontmatter.docx` 与 `frontmatter/frontmatter.pdf` 的前置页格式和文本取自学校公开的 Word 参考模板，其权利归学校所有，不属于 MIT 许可范围；
- “独创性声明”“学位论文版权使用授权书”等学校正式文本，请以学校最新版本为准。

如将本模板用于公开仓库，建议自行补充学校要求的版权与免责声明，并确认校徽等标识的使用是否符合学校规定。

## 贡献

欢迎通过 Issue 或 Pull Request 报告排版问题、补充说明或改进模板。提交前请确保不包含任何真实论文内容与个人信息。
