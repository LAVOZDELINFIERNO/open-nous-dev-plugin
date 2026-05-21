#!/usr/bin/env bash
# Reads a gstack SKILL.md on stdin, prints the same file with the gstack preamble removed.
# Strategy: pass through everything up to (but not including) the line
# starting with "<!-- AUTO-GENERATED", then skip until two ```bash...``` blocks
# (the gstack preamble) have been consumed, then pass through the rest.

set -euo pipefail

awk '
  BEGIN { phase = "pre"; fences = 0 }
  phase == "pre" {
    if ($0 ~ /^<!-- AUTO-GENERATED/) { phase = "skip"; next }
    print; next
  }
  phase == "skip" {
    if ($0 ~ /^```$/ || $0 ~ /^```bash$/ || $0 ~ /^```sh$/) {
      fences++
      if (fences == 4) { phase = "post" }   # 2 fences open + 2 close = 4
      next
    }
    next
  }
  phase == "post" { print }
'
