#!/usr/bin/env bash
# Deteksi disk eksternal di /run/media/$USER dengan pure bash (0 fork saat idle)

icon=$'\uf287'
base="/run/media/$USER"

shopt -s nullglob
mounts=("$base"/*)
shopt -u nullglob

count=${#mounts[@]}
if (( count > 0 )); then
    tip=""
    for m in "${mounts[@]}"; do
        name="${m##*/}"
        name="${name//\"/\\\"}"
        tip+="${name}\\n"
    done
    printf '{"text":"%s %d","tooltip":"%s","class":"active"}\n' "$icon" "$count" "${tip%\\n}"
else
    printf '{"text":"%s","tooltip":"Tidak ada disk eksternal","class":"idle"}\n' "$icon"
fi
