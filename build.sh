#!/usr/bin/env bash
# 编译精读文献报告（XeLaTeX + BibTeX，自动跑三遍并检查常见排版问题）
set -euo pipefail

TARGET="${1:-main.tex}"
BASE="${TARGET%.tex}"

echo "==> 第 1 遍 xelatex: $TARGET"
xelatex -interaction=nonstopmode -file-line-error -halt-on-error "$TARGET" >/dev/null

echo "==> bibtex: $BASE"
bibtex "$BASE" >/dev/null || true

echo "==> 第 2 遍 xelatex"
xelatex -interaction=nonstopmode -file-line-error -halt-on-error "$TARGET" >/dev/null

echo "==> 第 3 遍 xelatex"
xelatex -interaction=nonstopmode -file-line-error -halt-on-error "$TARGET" >/dev/null

LOG="${BASE}.log"
for pair in "LaTeX Error:^! LaTeX Error" "未定义引用:There were undefined (references|citations)" "缺字警告:Missing character" "Overfull 溢出:Overfull \\\\hbox"; do
    NAME="${pair%%:*}"
    PAT="${pair#*:}"
    CNT=$(grep -cE "$PAT" "$LOG" || true)
    if [ "$CNT" -gt 0 ]; then
        echo "  [注意] ${NAME}：${CNT} 处"
    fi
done

PAGES=$(grep -oE 'Output written on .*\([0-9]+ pages?' "$LOG" | grep -oE '[0-9]+' | tail -n 1 || echo "?")
echo "编译成功：${BASE}.pdf（${PAGES} 页）"
