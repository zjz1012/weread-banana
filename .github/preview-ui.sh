#!/bin/sh
# 在 GitHub 的虚拟屏幕上跑真实界面并截图。
# 书架没有微信登录，用本地示例书目；登录页走程序自己的界面。
set -eu
ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
BIN=$ROOT/build/banana/bin/weread
FONT=${FONT:-/usr/share/fonts/truetype/wqy/wqy-microhei.ttc}
OUT=$ROOT/dist/preview
mkdir -p "$OUT"

make_cover() {
  dest=$1
  color=$2
  label=$3
  png=${dest}.png
  convert -size 400x560 "xc:${color}" -font "$FONT" -pointsize 72 \
    -fill '#2C2416' -gravity center -annotate +0+0 "$label" "$png"
  cp "$png" "$dest"
}

prepare_shelf() {
  data=$1
  mkdir -p "$data/state/covers"
  make_cover "$data/state/covers/1001.img" 'rgb(231,201,138)' '三体'
  make_cover "$data/state/covers/1002.img" 'rgb(242,230,208)' '活着'
  make_cover "$data/state/covers/1003.img" 'rgb(215,227,200)' '百年孤独'
  cat > "$data/state/shelf.json" <<'EOF'
{
  "routePath": "/shelf",
  "state": {
    "shelf": {
      "books": [
        {"bookId": "1001", "title": "三体"},
        {"bookId": "1002", "title": "活着"},
        {"bookId": "1003", "title": "百年孤独"}
      ],
      "bookReaderUrls": [
        {"bId": "1001"},
        {"bId": "1002"},
        {"bId": "1003"}
      ]
    }
  }
}
EOF
}

capture() {
  name=$1
  data=$2
  proxy=$3
  delay=$4
  extra=$5
  xvfb-run -a -s '-screen 0 1024x768x24' \
    sh -c 'export SDL_VIDEODRIVER=x11 SDL_RENDER_DRIVER=software WEREAD_WINDOWED=1
           export http_proxy="$1" https_proxy="$1"
           "$2" --data "$3" --font "$4" --platform banana ui >/tmp/weread-ui.log 2>&1 &
           pid=$!
           sleep "$5"
           import -window root "$6" || xwd -root -silent | convert xwd:- "$6"
           if [ -n "$7" ]; then
             xdotool key Return || true
             sleep 8
             import -window root "$8" || xwd -root -silent | convert xwd:- "$8"
           fi
           kill "$pid" >/dev/null 2>&1 || true
           wait "$pid" || true
           echo "----- $6 -----"
           cat /tmp/weread-ui.log || true' \
    sh "$proxy" "$BIN" "$data" "$FONT" "$delay" "$OUT/$name.png" "$extra" "$OUT/${name}-qr.png"
}

SHELF=$(mktemp -d)
LOGIN=$(mktemp -d)
prepare_shelf "$SHELF"
capture shelf "$SHELF" "http://127.0.0.1:9" 5 ""
capture login "$LOGIN" "" 12 qr
ls -lh "$OUT"
