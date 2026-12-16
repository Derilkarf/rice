#!/usr/bin/env bash
# Script clipboard history dengan thumbnail preview untuk gambar di Rofi

set -u
tmp=$(mktemp -d /tmp/cliphist-thumbs.XXXXXX)
trap 'rm -rf "$tmp"' EXIT

selection=$(
  cliphist list | while IFS= read -r line; do
    id="${line%%$'\t'*}"
    if [[ "$line" == *"[[ binary data"* ]]; then
      ext=$(grep -oE 'png|jpg|jpeg|bmp|webp' <<< "$line" | head -n1)
      ext="${ext:-png}"
      printf '%s' "$id" | cliphist decode > "$tmp/$id.$ext"
      printf '%s\0icon\x1f%s\n' "$line" "$tmp/$id.$ext"
    else
      printf '%s\n' "$line"
    fi
  done | rofi -dmenu -p "Clipboard" -show-icons -theme-str 'element-icon { size: 3.2em; }'
)

[[ -n "$selection" ]] && printf '%s' "$selection" | cliphist decode | wl-copy
