% =======================================================
%   华中科技大学博士学位论文 LaTeX 模板类
%   文件名: hust_thesis.cls
%   适用: 理工科-博士
% =======================================================
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{hust_thesis}[2026/02/01 v1.0 HUST Thesis Template]

% 基于 ctexbook 文档类
% 说明：不在此处强制 fontset —— ctexbook 会自动检测环境
% （本地 Windows 用 windows 字库，在线/Linux 用 fandol 字库）。
% 单独的楷体(hustkai/hwkaiti)在下方 fontspec 加载后按需回退。
\LoadClass[12pt, a4paper, openany, oneside]{ctexbook}

% =======================================================
%   1. 基础宏包加载
% =======================================================
\RequirePackage{fancyhdr} 
\RequirePackage{setspace}
\RequirePackage{fontspec}
% 本地/在线字体判定开关：检测到 Windows 中文字体(SimSun)则判为本地环境
\newif\ifhustlocalfont
\IfFontExistsTF{SimSun}{\hustlocalfonttrue}{\hustlocalfontfalse}
\RequirePackage{amsmath, amssymb, graphicx, caption, array, booktabs, calc, longtable, tabularx}
\RequirePackage{enumitem}
\RequirePackage{xcolor} % 引入颜色宏包
\RequirePackage{titletoc} % 引入目录定制宏包

% =======================================================
%   biblatex 参考文献配置
% =======================================================
% 为远程编译环境内嵌中文本地化文件（支持等）
\begin{filecontents}[overwrite]{chinese.lbx}
\ProvidesFile{chinese.lbx}
[\abx@lbxid]
\InheritBibliographyExtras{english}
\DeclareBibliographyStrings{%
  inherit   = {english},
  andothers = {{等}{等}},
}
\endinput
\end{filecontents}

\RequirePackage[
    backend=biber,
    style=numeric,
    sorting=none,
    maxbibnames=6,
    minbibnames=6,
    giveninits=true,
    doi=false,
    isbn=false,
    url=false
]{biblatex}

% 参考文献默认不打印 DOI 与 ISBN；URL 的设置见下方 GB/T 7714 补丁。
% 如只需部分条目类型保留 URL/DOI，可在此处按 entrytype 单独开启：
% \ExecuteBibliographyOptions[misc]{url=true,doi=true}
% \ExecuteBibliographyOptions[report]{url=true,doi=true}

\DeclareLanguageMapping{chinese}{chinese}
\AtEveryBibitem{\clearfield{note}}
\DefineBibliographyStrings{chinese}{andothers = {等},}

% 去掉标题引号
\DeclareFieldFormat[article,inproceedings,report,thesis,misc,book,inbook,incollection,manual]{title}{#1}
\DeclareFieldFormat[article,inproceedings]{titlecase}{#1}
\renewcommand{\mkbibquote}[1]{#1}
\renewbibmacro*{volume+number+eid}{%
  \printfield{volume}%
  \iffieldundef{number}{}{\printtext[parens]{\printfield{number}}}%
}
% article: 期刊. 年, 卷(期): 页码  —— 去掉年份括号
\renewbibmacro*{issue+date}{%
  \printfield{issue}%
  \setunit{\addcomma\space}%
  \printfield{year}%
}
% 交换年与卷顺序
\renewbibmacro*{journal+issuetitle}{%
  \usebibmacro{journal}%
  \setunit*{\adddot\space}%
  \iffieldundef{series}
    {}
    {\newunit%
     \printfield{series}%
     \setunit{\addcomma\space}}%
  \usebibmacro{issue+date}%
  \setunit{\addcomma\space}%
  \usebibmacro{volume+number+eid}%
}
% 去掉页码前的 "pp."
\DeclareFieldFormat[article,inproceedings,inbook,incollection]{pages}{#1}
% 作者逗号分隔，去掉 and
\DeclareDelimFormat{finalnamedelim}{\addcomma\space}
\DeclareDelimFormat{multinamedelim}{\addcomma\space}
% 普通短横线
\renewcommand{\bibrangedash}{-}
% 期刊会议不用斜体
\DeclareFieldFormat{journaltitle}{#1}
\DeclareFieldFormat{booktitle}{#1}
% 去掉 "in:" 前缀
\renewbibmacro{in:}{}
% et al + 学位论文中文化
\DefineBibliographyStrings{english}{
    andothers = {et al},
    phdthesis = {博士学位论文},
    mathesis  = {硕士学位论文},
}

% ===== GB/T 7714-2025 著录补丁（迭代测试用）=====
\ExecuteBibliographyOptions{date=iso8601, url=true}
% 责任者：姓前名后，名缩写不加点（国标 7.1.1，示例 Einstein A / Myburg A A）
\DeclareNameAlias{author}{family-given}
\DeclareNameAlias{editor}{family-given}
\DeclareNameAlias{sortname}{family-given}
\renewcommand*{\revsdnamepunct}{\addspace}
\renewcommand*{\bibinitperiod}{}
% 电子资源载体标识：仅对纯电子资源（misc，[EB/OL]）加 /OL；
% 正式发表的期刊、会议、图书等不再因 DOI/URL 追加 /OL（国标 7.3、附录 A.2）
\newtoggle{hustol}
\AtEveryBibitem{%
  \settoggle{hustol}{false}%
  \ifentrytype{misc}{%
    \iffieldundef{doi}{\iffieldundef{url}{}{\settoggle{hustol}{true}}}{\settoggle{hustol}{true}}%
  }{}%
}
\newcommand*\hustcarrier[1]{#1\iftoggle{hustol}{/OL}{}}
% 文献类型标识（国标 7.3 + 附录 A.1）
\DeclareFieldFormat[article]{title}{#1[{\def\CJKecglue{}\hustcarrier{J}]}}
\DeclareFieldFormat[inproceedings]{title}{#1[{\def\CJKecglue{}\hustcarrier{C}]}}
\DeclareFieldFormat[book]{title}{#1[\hustcarrier{M}]}
\DeclareFieldFormat[inbook]{title}{#1[\hustcarrier{M}]}
\DeclareFieldFormat[incollection]{title}{#1[\hustcarrier{M}]}
\DeclareFieldFormat[thesis]{title}{#1[{\def\CJKecglue{}\hustcarrier{D}]}}

\DeclareFieldFormat[report]{title}{#1[{\def\CJKecglue{}\hustcarrier{R}]}}
\DeclareFieldFormat[misc]{title}{#1[{\def\CJKecglue{}\hustcarrier{EB}]}}
\DeclareFieldFormat[manual]{title}{#1[{\def\CJKecglue{}\hustcarrier{S}]}}
\DeclareFieldFormat{url}{\url{#1}}
% 期刊（国标 8.5）：责任者. 题名[J]. 刊名, 年, 卷(期): 起页-止页
\DeclareBibliographyDriver{article}{%
  \usebibmacro{bibindex}%
  \usebibmacro{begentry}%
  \usebibmacro{author/translator+others}%
  \setunit{\printdelim{nametitledelim}}\newblock
  \usebibmacro{title}%
  \setunit*{\addcomma\space}%
  \printfield{journaltitle}%
  \setunit*{\addcomma\space}%
  \printfield{year}%
  \setunit*{\addcomma\space}%
  \printfield{volume}%
  \iffieldundef{number}{}{\printtext[parens]{\printfield{number}}}%
  \setunit*{\addcolon\space}%
  \printfield{pages}%
  \usebibmacro{finentry}%
}
% 会议录（国标 8.6）：责任者. 题名[C]//会议名称, 会议年份: 起页-止页
\DeclareBibliographyDriver{inproceedings}{%
  \usebibmacro{bibindex}%
  \usebibmacro{begentry}%
  \usebibmacro{author/translator+others}%
  \setunit{\printdelim{nametitledelim}}\newblock
  \usebibmacro{title}%
  \setunit{\addslash\addslash}%
  \iffieldundef{eventtitle}{\printfield{booktitle}}{\printfield{eventtitle}}%
  \setunit*{\addcomma\space}%
  \printfield{year}%
  \setunit*{\addcolon\space}%
  \printfield{pages}%
  \usebibmacro{finentry}%
}
% 图书（国标 8.2）
\DeclareBibliographyDriver{book}{%
  \usebibmacro{bibindex}%
  \usebibmacro{begentry}%
  \usebibmacro{author/translator+others}%
  \setunit{\printdelim{nametitledelim}}\newblock
  \usebibmacro{title}%
  \setunit*{\adddot\space}%
  \printfield{edition}%
  \setunit*{\adddot\space}%
  \printlist{location}%
  \setunit*{\addcolon\space}%
  \printlist{publisher}%
  \setunit*{\addcomma\space}%
  \printfield{year}%
  \usebibmacro{finentry}%
}
% 专著析出文献（国标 8.2 / 8.3）：责任者. 题名[M]//编者. 书名. 出版地: 出版者, 出版年: 页码
\newbibmacro*{hustincollection}{%
  \usebibmacro{bibindex}%
  \usebibmacro{begentry}%
  \usebibmacro{author/translator+others}%
  \setunit{\printdelim{nametitledelim}}\newblock
  \usebibmacro{title}%
  \setunit{\addslash\addslash}%
  \ifnameundef{editor}
    {}
    {\printnames{editor}%
     \setunit{\adddot\space}}%
  \printfield{booktitle}%
  \setunit*{\adddot\space}%
  \printlist{location}%
  \setunit*{\addcolon\space}%
  \printlist{publisher}%
  \setunit*{\addcomma\space}%
  \printfield{year}%
  \setunit*{\addcolon\space}%
  \printfield{pages}%
  \usebibmacro{finentry}%
}
\DeclareBibliographyDriver{inbook}{\usebibmacro{hustincollection}}
\DeclareBibliographyDriver{incollection}{\usebibmacro{hustincollection}}
% 学位论文（国标 8.7）
\DeclareBibliographyDriver{thesis}{%
  \usebibmacro{bibindex}%
  \usebibmacro{begentry}%
  \usebibmacro{author/translator+others}%
  \setunit{\printdelim{nametitledelim}}\newblock
  \usebibmacro{title}%
  \setunit*{\adddot\space}%
  \printlist{location}%
  \setunit*{\addcolon\space}%
  \printlist{institution}%
  \setunit*{\addcomma\space}%
  \printfield{year}%
  \usebibmacro{finentry}%
}
% 报告（国标 8.8）
\DeclareBibliographyDriver{report}{%
  \usebibmacro{bibindex}%
  \usebibmacro{begentry}%
  \usebibmacro{author/translator+others}%
  \setunit{\printdelim{nametitledelim}}\newblock
  \usebibmacro{title}%
  \setunit*{\adddot\space}%
  \printfield{number}%
  \setunit*{\adddot\space}%
  \printlist{institution}%
  \setunit*{\addcomma\space}%
  \printdate%
  \setunit*{\adddot\space}%
  \printfield{url}%
  \usebibmacro{finentry}%
}
% biber 在 \begin{document} 会重置这两个宏，必须在此处改
\AtBeginDocument{%
  \renewcommand{\bibrangedash}{-}%
  \renewcommand{\finentrypunct}{}%
}
% 正文引用采用上标法：序号置于方括号内并以上标排印
% （GB/T 7714-2025 顺序编码制，9.2.1.1）
\newcommand{\mkbibsuperbracket}[1]{\mkbibsuperscript{\mkbibbrackets{#1}}}
\DeclareCiteCommand{\cite}[\mkbibsuperbracket]
  {\usebibmacro{prenote}}
  {\usebibmacro{citeindex}\usebibmacro{cite}}
  {\multicitedelim}
  {\usebibmacro{postnote}}

% 自定义 bib 资源加载命令（方便后续切换 bib 文件）
\newcommand{\hustaddbibresource}[1]{\addbibresource{#1}}

% 部分 bib 条目的 note 字段使用 \DOI{...}，此处提供定义避免未定义控制序列
\providecommand{\DOI}[1]{DOI:~#1}

% 自定义参考文献输出命令
\newcommand{\hustprintbibliography}{%
    \chapter*{参考文献}%
    \addcontentsline{toc}{chapter}{参考文献}%
    \printbibliography[heading=none]%
}

% 自定义下划线命令，方便填空对齐
\newcommand{\fillin}[2][6cm]{\underline{\makebox[#1][c]{#2}}}
% 自定义两端对齐的文字盒子（用于“指导教师”等标签的对齐）
\newcommand{\justified}[2][5em]{\makebox[#1][s]{#2}}
% 页面设置
% 修改：宽16cm (left=2.5, right=2.5 -> 21-5=16)
% 页眉顶端距离1.5cm: 通过调整 headheight 和 headsep
% top=4.5cm (Word模板). headheight=1.0cm. headsep=0.5cm.
% 页眉顶 = 4.5-0.5-1.0=3.0cm. 正文顶=4.5cm
% 页脚红线距底=23.4mm (Word). footskip=1.3. 3.0-1.3=1.7
% 正文下留白：文字下线(26.9cm)上方保留 0.76cm（1.5行距），即正文/脚注区实际
% 结束于 26.14cm——正文最后一行距文字下线 ≥1.5×正文行距（评判标准）；
% 脚注字体略小可稍近但仍限。textheight 由 22.4cm 减为 21.64cm，footskip
% 相应减 0.76cm 以保持页脚红线/页码位置不变（26.9→26.14 生效后校对）。
\RequirePackage[
    top=4.5cm,
    bottom=2.8cm,
    left=2.8cm,
    right=2.8cm,
    headheight=28.7pt,
    headsep=0.5cm,
    footskip=1.25cm
]{geometry}
% 在 geometry 计算之后直接收缩正文高度：底部留白按 Word 模板实测基准
% （正文最后一行墨迹距文字下线 26.9cm ≈ 0.48cm，即 Word 文档网格 0.55cm/格
% 的约 0.9 格；其余空白随每页行文自然变化 0.27–0.77cm）。textheight 22.15cm
% 使正文/脚注区结束于 26.65cm；footskip=1.25cm 为实测拟合值，保持页脚红线
% 27.36cm / 页码底 27.99cm（距页底 1.7cm）不变。
% LaTeX2e 手册：\footskip = 正文最后一行基线→页脚基线，故 textheight 收缩后
% 以 footskip 补偿即可保住页脚定位（见 texdoc latex2e “\footskip”）。
% 脚注墨迹距文字下线 0.51–0.89cm（≥1 倍小五行距 0.32cm ✓）。
\setlength{\textheight}{22.15cm}%
% 页眉/页脚横线相对正文每边外突0.3cm（对齐Word模板：红线16cm > 正文15.4cm）
\RequirePackage{fancyhdr}
\setlength{\fancyheadoffset}{0.3cm}%
\setlength{\fancyfootoffset}{0.4cm}%
\RequirePackage[colorlinks=true, linkcolor=black, citecolor=black, urlcolor=black]{hyperref}
\RequirePackage[nameinlink]{cleveref}

% =======================================================
%   2. 字体与字号定义
% =======================================================
% 中文字体设置 (ctex 默认会配置好，这里做加强确保)
\IfFontExistsTF{Times New Roman}{\setmainfont{Times New Roman}}{\setmainfont{TeX Gyre Termes}}% 在线(Overleaf)缺 Times New Roman 时回退到度量兼容的 TeX Gyre Termes
% 设置楷体并将 AutoFakeBold 开启，以便支持加粗
% 跟随全局字库开关：本地用 KaiTi，在线用 FandolKai(按文件名加载)
\ifhustlocalfont
    \setCJKfamilyfont{hustkai}{KaiTi}[AutoFakeBold=2.5]
    \setCJKfamilyfont{zhsong}{SimSun}[AutoFakeBold=2.5]
    \setCJKfamilyfont{zhhei}{SimHei}[AutoFakeBold=2.5]
\else
    \setCJKfamilyfont{hustkai}{FandolKai-Regular.otf}[AutoFakeBold=2.5]
    \setCJKfamilyfont{zhsong}{FandolSong-Regular.otf}[AutoFakeBold=2.5]
    \setCJKfamilyfont{zhhei}{FandolHei-Regular.otf}[AutoFakeBold=2.5]
\fi
\newcommand{\kaishubold}{\CJKfamily{hustkai}\bfseries}

% 字号命令 (使用 providecommand 防止冲突)
\providecommand{\yihao}{\fontsize{26pt}{39pt}\selectfont}
\providecommand{\xiaoer}{\fontsize{18pt}{27pt}\selectfont}
\providecommand{\sanhao}{\fontsize{16pt}{24pt}\selectfont}
\providecommand{\sihao}{\fontsize{14pt}{21pt}\selectfont}
\providecommand{\xiaosi}{\fontsize{12pt}{18pt}\selectfont}
\providecommand{\wuhao}{\fontsize{10.5pt}{15.75pt}\selectfont}

% 字体命令别名 (防止ctex未定义)
\providecommand{\songti}{\CJKfamily{zhsong}}
\providecommand{\heiti}{\CJKfamily{zhhei}}
\providecommand{\kaishu}{\CJKfamily{zhkai}}

% =======================================================
%   3. 版式具体设置
% =======================================================

% 全局行距：1.5倍（使用 setspace 全局控制）
\setstretch{1.5}
% 硬性填满页面：正文必须顶到页底，绝不留白（允许标题单独位于页底、不抱团、不推移）
\flushbottom
% 关闭孤行/寡行/标题绑定等所有阻止断页的惩罚，使断页可发生在任意位置
\clubpenalty=0
\widowpenalty=0
\displaywidowpenalty=0
\interlinepenalty=0
\brokenpenalty=0
\predisplaypenalty=0
\postdisplaypenalty=0
% 允许"标题之后"断页：标题可停留在页面最底部，正文接排到下一页开头
\makeatletter
\@ifpackageloaded{etoolbox}{}{\RequirePackage{etoolbox}}
\AtBeginEnvironment{tabular}{\wuhao}
\AtBeginEnvironment{tabularx}{\wuhao}
\patchcmd{\@afterheading}{\@nobreaktrue}{\@nobreakfalse}{}{}
\makeatother

% 强制首行缩进 2 字符
\setlength{\parindent}{2em}
% 段间距给一点弹性(plus)，供 \flushbottom 撑满页面；页面本身够满时不拉伸
\setlength{\parskip}{0pt}

% 列表样式：统一为 (1)(2) 编号，首行缩进2em，后续行不缩进
\setlist[enumerate]{
    label=（\arabic*）, 
    leftmargin=0pt,
    itemindent=2em,
    labelwidth=0pt,
    labelsep=0.5em,
    align=left,
    itemsep=0pt,% 与正文 \parskip 弹性一致，撑满页面时编号项与普通段落间距同步
    topsep=0pt,
    parsep=0pt,
    partopsep=0pt,
    listparindent=-2em
}
\renewenvironment{itemize}{\begin{enumerate}}{\end{enumerate}}

% 章节点标题样式 (根据理工科模板调整)
\ctexset{
    chapter = {
        format = \centering\heiti\bfseries\sanhao,
        name = {},
        number = \arabic{chapter},
        beforeskip = 15.5bp,      % 使用bp(磅)确保严格对齐Word，Word里的磅是bp
        afterskip = 14bp,         % 使用bp
        fixskip = true,           % 如果第一页则禁止忽略beforeskip，严格固定间距
        break = {\raggedbottom\clearpage\flushbottom},% 章末最后一页自然干净留白(不拉松)；新章正文恢复撑满
    },
    section = {
        format = \raggedright\heiti\bfseries\sihao, % 节标题：黑体加粗四号，左对齐
        beforeskip = 20bp, % 正文→节: ~21.9pt (Word: 21.65pt)
        afterskip = 23bp,  % 节→小节: max(23,18)=23bp → ~19.4pt (Word: 19.68pt)
        fixskip = true,
    },
    subsection = {
        format = \heiti\bfseries\xiaosi, % 小节：黑体加粗小四
        beforeskip = 18bp, % 正文→小节/配合section.afterskip实现节→小节间距
        afterskip = 16bp,  % 小节→正文: ~14.1pt (Word: 13.97pt)
        fixskip = true,
    },
    appendix = {
        numbering = true,
        number = \arabic{chapter},
        name = {附录\space,}, 
    }
}

% =======================================================
%   目录设置 (基于 titletoc) —— 样式皮肤文件化
% =======================================================
% 目录整体样式由独立皮肤文件提供；切换只需改下面一行 \input：
%   toc_style_a.tex     Word 模板：大章加粗无点线无页码、非罗马页码加括号、章号顶左 【当前默认】
%   toc_style_b.tex     学长模板：目录页无页眉页脚页码、节条目缩进两字符、正文章为“第N章”
%   toc_style_orig.tex  原版：宋体四号/点线引导/页码无括号（分支改造前状态，保留备查）
% 各皮肤文件自带 \tableofcontents 钩子、\titlecontents 定义及所需的 \ctexset 覆盖。
% 约定：目录只列到二级标题（章、节）。
\setcounter{tocdepth}{1}
\input{toc_style_a}%

% 图表标题设置（五号、居中、固定 1.5 倍行距）
\DeclareCaptionFont{wuhao}{\def\baselinestretch{1}\fontsize{10.5pt}{15.75pt}\selectfont}
\captionsetup{font=wuhao, labelfont=wuhao, textfont=wuhao, justification=centering, singlelinecheck=false, labelsep=quad, skip=0pt, format=plain}
\captionsetup[figure]{font=wuhao, labelfont=wuhao, textfont=wuhao, justification=centering, singlelinecheck=false}
\captionsetup[table]{font=wuhao, labelfont=wuhao, textfont=wuhao, justification=centering, singlelinecheck=false}
% 浮动体与正文间距\setlength{\textfloatsep}{8pt}
\setlength{\intextsep}{8pt}
\setlength{\floatsep}{8pt}
\setlength{\belowcaptionskip}{0pt}
\setlength{\abovecaptionskip}{0pt}
% 交叉引用名称设
\crefname{equation}{式}{式}
\crefname{figure}{图}{图}
\crefname{table}{表}{表}
\crefname{chapter}{第}{章}
\crefname{section}{节}{节}

% =======================================================
%   4. 页眉页脚设置
% =======================================================
\pagestyle{fancy}
\fancyhf{} 

% 定义红色双线（文武线）宏
% Word 3磅双线 (Composite Type Double Line)
% 总高度 3bp. 结构估算：线 0.75bp + 间隙 1.5bp + 线 0.75bp = 3bp
\newcommand{\makeheadrule}{%
    \hbox to\headwidth{%
        \color{red}%
        \vbox{%
            \vskip -3.1pt%
            \hrule height 1pt width\headwidth%
            \vskip 1pt%
            \hrule height 1pt width\headwidth%
            \vskip 3.1pt%
        }%
    }%
}
\newcommand{\makefootrule}{%
    \vspace*{0.01cm}% 红线置于正文底端与页码之间 (Word:23.3mm from bottom)
    \hbox to\headwidth{\color{red}\leaders\hrule height \footrulewidth\hfill}%
    \vspace*{-0.01cm}%
}

% 设置 Fancy 样式（默认样式）
% 页眉华文楷体：跟随全局字库开关；本地优先 STKaiti，退回 KaiTi；在线用 FandolKai
\ifhustlocalfont
    \IfFontExistsTF{STKaiti}
        {\setCJKfamilyfont{hwkaiti}{STKaiti}[AutoFakeBold=2.5]}
        {\setCJKfamilyfont{hwkaiti}{KaiTi}[AutoFakeBold=2.5]}
\else
    \setCJKfamilyfont{hwkaiti}{FandolKai-Regular.otf}[AutoFakeBold=2.5]
\fi
\newcommand{\huawenkaiti}{\CJKfamily{hwkaiti}}

% 页眉文字：可在 main.tex 导言区用 \renewcommand{\hustheadertext}{...} 修改
\newcommand{\hustheadertext}{华中科技大学博士学位论文}

\fancyhead[C]{%
    \textcolor{red}{%
        \fontsize{16.5bp}{25bp}\selectfont%
        \huawenkaiti\bfseries% 启用粗体
        \ziju{0.78}% 字间距 0.78em（对齐模板 w:spacing 20 + 字间空格的墨迹宽度 11.93cm）
        \hustheadertext%
    }%
} 
\fancyfoot[C]{\songti\wuhao\thepage}
\renewcommand{\headrulewidth}{0pt}
\renewcommand{\headrule}{\makeheadrule}
\renewcommand{\footrulewidth}{0.75pt}
\renewcommand{\footrule}{\makefootrule}

% 重定义 Plain 样式（用于章首页、目录页）
\fancypagestyle{plain}{%
    \fancyhf{}%
    \fancyhead[C]{%
        \textcolor{red}{%
            \fontsize{16.5bp}{25bp}\selectfont%
            \huawenkaiti\bfseries%
            \ziju{0.78}%
            \hustheadertext%
        }%
    }%
    \fancyfoot[C]{\songti\wuhao\thepage}%
    \renewcommand{\headrulewidth}{0pt}%
    \renewcommand{\headrule}{\makeheadrule}%
    \renewcommand{\footrulewidth}{0.75pt}%
    \renewcommand{\footrule}{\makefootrule}%
}

% =======================================================
%   5. 常用环境定义
% =======================================================

% 定义中文摘要环境
\newenvironment{cnabstract}{
    \newpage
    \phantomsection
    \addcontentsline{toc}{chapter}{\texorpdfstring{摘\quad 要}{摘要}}
    \chapter*{摘\quad 要}
    \songti\fontsize{12pt}{14.5pt}\selectfont % 宋体小四，配合全局 \setstretch{1.5} 得 21.75pt 行距（与正文一致）
    \setlength{\parindent}{2em}% 强制首行缩进
    \par% 确保进入段落模式
}{
    \par
}

% 定义中文关键词命令
\newcommand{\cnkeywords}[1]{
    \vspace{1em}
    \noindent\textbf{关键词：}#1
}

% 定义英文摘要环境
\newenvironment{enabstract}{
    \newpage
    \phantomsection
    \addcontentsline{toc}{chapter}{Abstract}
    \chapter*{Abstract}
    \par
}

% 定义英文关键词命令
\newcommand{\enkeywords}[1]{
    \vspace{1em}
    \noindent\textbf{Key words: }#1
}

% =======================================================
%   脚注格式设置（按学位论文格式规范 2.13 注释体例：① + 每页重编 + 小五宋体/单倍行距）
% =======================================================
\RequirePackage[perpage,bottom]{footmisc}
% 带圈序号 ①②③ 需由中文字体承担：U+2460–2473 默认被判为拉丁字符，
% Times New Roman 无此字形（实测 Missing character），故改划入 CJK 字符类。
\xeCJKDeclareCharClass{CJK}{"2460 -> "2473}
\renewcommand{\thefootnote}{%
  \ifcase\value{footnote}%
  \or ①\or ②\or ③\or ④\or ⑤\or ⑥\or ⑦\or ⑧\or ⑨\or ⑩%
  \or ⑪\or ⑫\or ⑬\or ⑭\or ⑮\or ⑯\or ⑰\or ⑱\or ⑲\or ⑳%
  \else \arabic{footnote}%
  \fi
}

% =======================================================
%   脚注与页脚距离对齐 Word 模板（脚注留在正文范围内，不侵入页脚区）
% =======================================================
% Word 实测：脚注文字底距页脚红线 0.72cm；分隔线 2.80–7.88cm（5.08cm 长），
%           分隔线→脚注文字顶 0.41cm。LaTeX 默认脚注块贴正文区底端（26.9cm），
% 此处：1) \footnoterule 显式 2in（5.08cm）并加大与脚注文字的间距（约 0.41cm）；
%      2) \@makefntext 每条脚注末尾追加 0.22cm 空隙（随 \footins 盒被内核预留计数，
%         身体正文按规定收缩），使脚注底距页脚红线约 0.72cm（无脚注页不受影响）。
\makeatletter
\renewcommand{\footnoterule}{\kern-3\p@\hrule\@width 2in\kern 11.7\p@}
\renewcommand\@makefntext[1]{%
  \noindent{\zihao{-5}\songti\linespread{1}\selectfont\@makefnmark\hspace{1em}#1}%
  \par\vskip 0.6cm%
}
% 脚注分隔线距正文最后一行 = 1.5 个 Word 文档网格单元（0.55cm/格 → 0.825cm），
% 与模板实测 0.87cm（正文末行墨迹 24.85→分隔线 25.72）一致；
% \skip\footins 取 0.87cm，实测正文最后一行→分隔线 ≈0.84cm。
% 分隔线→脚注 0.41cm、脚注距页脚红线 ≥0.6cm，均不侵入页脚区。
\setlength{\skip\footins}{0.87cm}%
\makeatother
\endinput
