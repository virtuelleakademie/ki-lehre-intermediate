#!/usr/bin/env bash
# Build notes-uebersicht.pdf: slide titles and presenter notes of both decks.
# Run from anywhere: bash scripts/notes-pdf.sh  (needs only Quarto)
set -euo pipefail
cd "$(dirname "$0")/.."

decks="slides/wie-menschen-lernen slides/ki-und-lernen"

{
  cat <<EOF
---
title: "Folien und Notes"
subtitle: "Workshop KI in der Hochschullehre (Intermediate)"
date: "Stand: $(date +%d.%m.%Y)"
lang: de
papersize: a4
margin: {x: 1.8cm, y: 1.6cm}
fontsize: 10pt
mainfont: Arial
header-includes: |
  \`\`\`{=typst}
  #show heading.where(level: 1): set block(above: 1.6em, below: 0.8em)
  #show heading.where(level: 2): set text(size: 10.5pt)
  #show heading.where(level: 2): set block(above: 1.1em, below: 0.5em)
  \`\`\`
---

EOF
  for deck in $decks; do
    quarto pandoc -f markdown "$deck/index.qmd" -L scripts/notes-extract.lua -t markdown
    echo
  done
} | quarto pandoc -f markdown -s -t typst -o notes-uebersicht.typ

quarto typst compile notes-uebersicht.typ notes-uebersicht.pdf
rm notes-uebersicht.typ
echo "notes-uebersicht.pdf"
