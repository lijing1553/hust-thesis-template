<#
导出 Word 前置页为 PDF（Windows + Microsoft Word COM）。

用法（在模板根目录或任意位置运行均可）：
  powershell -ExecutionPolicy Bypass -File scripts\export_frontmatter.ps1
  powershell -ExecutionPolicy Bypass -File scripts\export_frontmatter.ps1 -Docx frontmatter\frontmatter.docx -Pdf frontmatter\frontmatter.pdf

说明：
- 默认读取 frontmatter/frontmatter.docx，输出 frontmatter/frontmatter.pdf；
- 需要本机安装 Microsoft Word；
- 这是可选脚本，也可以在 Word 中选择“文件 → 导出 → 创建 PDF”，
  但请确保只导出前置页，不要导出整个学位论文。
#>
param(
    [string]$Docx = "",
    [string]$Pdf = ""
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
if (-not $Docx) { $Docx = Join-Path $root "frontmatter\frontmatter.docx" }
if (-not $Pdf)  { $Pdf  = Join-Path $root "frontmatter\frontmatter.pdf" }

if (-not (Test-Path -LiteralPath $Docx)) {
    throw "未找到 Word 文档：$Docx"
}
$Docx = (Resolve-Path -LiteralPath $Docx).Path
$Pdf = [System.IO.Path]::GetFullPath($Pdf)
$pdfDir = Split-Path -Parent $Pdf
if ($pdfDir -and -not (Test-Path -LiteralPath $pdfDir)) {
    New-Item -ItemType Directory -Path $pdfDir -Force | Out-Null
}
if (Test-Path -LiteralPath $Pdf) {
    Remove-Item -LiteralPath $Pdf -Force
}

$word = New-Object -ComObject Word.Application
$word.Visible = $false
$word.DisplayAlerts = 0
try {
    $doc = $word.Documents.Open($Docx, $false, $true)
    $doc.ExportAsFixedFormat($Pdf, 17)
    $doc.Close(0)
}
finally {
    $word.Quit()
    [System.Runtime.InteropServices.Marshal]::ReleaseComObject($word) | Out-Null
}

if (Test-Path -LiteralPath $Pdf) {
    Write-Output ("OK " + $Pdf)
}
else {
    throw "导出失败：$Pdf"
}
