<#
.SYNOPSIS
    编译精读文献报告（XeLaTeX + BibTeX，自动跑三遍并清理中间文件）。

.EXAMPLE
    pwsh -File build.ps1                     # 在当前目录编译 main.tex
    pwsh -File build.ps1 -Target my.tex      # 编译指定主文件
    pwsh -File build.ps1 -Clean              # 只删除中间文件
    pwsh -File build.ps1 -Watch              # 改文件自动重编译（需要 latexmk）

.NOTES
    依赖：TeX Live 2025（xelatex / bibtex 在 PATH 中）。
    如需更高兼容性，也可直接用 latexmk -xelatex main.tex。
#>
[CmdletBinding()]
param(
    [string]$Target = 'main.tex',
    [switch]$Clean,
    [switch]$Watch,
    [switch]$Quiet
)

$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot

function Write-Step($msg) { if (-not $Quiet) { Write-Host "==> $msg" -ForegroundColor Cyan } }

function Remove-Aux {
    $base = [IO.Path]::GetFileNameWithoutExtension((Resolve-Path $Target))
    $exts = 'aux','bbl','blg','log','out','toc','lof','lot','fls','fdb_latexmk','synctex.gz','xdv'
    foreach ($e in $exts) {
        $p = Join-Path $PSScriptRoot "$base.$e"
        if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Force }
    }
    if (-not $Quiet) { Write-Host "已清理 $base.* 中间文件" -ForegroundColor DarkGray }
}

if ($Clean) { Remove-Aux; return }

foreach ($cmd in 'xelatex','bibtex') {
    if (-not (Get-Command $cmd -ErrorAction SilentlyContinue)) {
        throw "找不到 $cmd，请确认 TeX Live 已安装且在 PATH 中。"
    }
}

if ($Watch) {
    if (-not (Get-Command latexmk -ErrorAction SilentlyContinue)) { throw "找不到 latexmk，无法使用 -Watch。" }
    & latexmk -xelatex -pvc -interaction=nonstopmode -synctex=1 $Target
    return
}

$base = [IO.Path]::GetFileNameWithoutExtension((Resolve-Path $Target))
$log  = Join-Path $PSScriptRoot "$base.log"

function Invoke-XeLaTeX([string]$tag) {
    Write-Step "$tag xelatex"
    $out = & xelatex -interaction=nonstopmode -file-line-error -halt-on-error -synctex=1 $Target 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host $out -ForegroundColor DarkGray
        throw "xelatex 在 $tag 阶段失败，详见 $log"
    }
}

Invoke-XeLaTeX '第 1 遍'
Write-Step 'bibtex'
$bibOut = & bibtex $base 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host $bibOut -ForegroundColor DarkGray
    throw "bibtex 失败，详见 $base.blg"
}
Invoke-XeLaTeX '第 2 遍'
Invoke-XeLaTeX '第 3 遍'

# ---- 编译结果核查：报错、未定义引用、溢出 -------------------------------
$text = Get-Content -LiteralPath $log -Raw
$checks = @(
    @{ Name = 'LaTeX Error';      Pattern = '^! LaTeX Error' },
    @{ Name = '未定义引用/标签';  Pattern = 'There were undefined (references|citations)' },
    @{ Name = '缺字警告';         Pattern = 'Missing character' },
    @{ Name = 'Overfull 溢出';    Pattern = 'Overfull \\hbox' }
)
foreach ($c in $checks) {
    $hits = [regex]::Matches($text, $c.Pattern, 'Multiline')
    if ($hits.Count -gt 0) {
        Write-Host ("  [注意] {0}：{1} 处" -f $c.Name, $hits.Count) -ForegroundColor Yellow
    }
}
$pages = [regex]::Match($text, 'Output written on .*?\((\d+) pages?').Groups[1].Value
$pdf = Join-Path $PSScriptRoot "$base.pdf"
if (Test-Path -LiteralPath $pdf) {
    $size = [math]::Round((Get-Item -LiteralPath $pdf).Length / 1KB, 1)
    Write-Host "编译成功：$base.pdf（$pages 页，$size KB）" -ForegroundColor Green
} else {
    throw '未生成 PDF。'
}
