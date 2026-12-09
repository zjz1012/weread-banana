#!/bin/sh
# BananaOS Ports 入口。把本文件复制到 /data/roms/ports/WeRead.sh
# 程序和资源放在 /data/weread/
DIR=/data/weread
FONT=/usr/share/banana/rnds/fonts/fusion-pixel-12px-proportional-zh_hans.ttf
mkdir -p "$DIR"
cd "$DIR" || exit 1
export LD_LIBRARY_PATH="$DIR/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export SDL_VIDEODRIVER="${SDL_VIDEODRIVER:-kmsdrm}"
export SDL_AUDIODRIVER=dummy
exec "$DIR/weread" --data "$DIR" --font "$FONT" --platform banana ui
