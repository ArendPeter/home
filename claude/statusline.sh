#!/bin/sh
input=$(cat)
total=$(echo "$input" | jq -r '.context_window.total_input_tokens // 0')
pct=$(echo "$input" | jq -r '.context_window.used_percentage // empty')

if [ -n "$total" ] && [ "$total" -gt 0 ] 2>/dev/null; then
  k=$(awk "BEGIN { v = $total / 1000; if (v >= 10) { printf \"%.0fk\", v } else { printf \"%.1fk\", v } }")
  if [ -n "$pct" ]; then
    pct_fmt=$(awk "BEGIN { printf \"%.0f%%\", $pct }")
    printf '\033[1;33m%s\033[0m (%s)' "$k" "$pct_fmt"
  else
    printf '\033[1;33m%s\033[0m' "$k"
  fi
fi
