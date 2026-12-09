#!/bin/sh
# 虚拟机开两块 1024x768 屏幕，对应掌机的上屏和下屏。
# 程序只会在第一块上画窗口。书架用示例书，登录页走真实界面。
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
        {"bookId": "1001", "title": "三体", "cover": "local://1001"},
        {"bookId": "1002", "title": "活着", "cover": "local://1002"},
        {"bookId": "1003", "title": "百年孤独", "cover": "local://1003"}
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

grab() {
  label=$1
  case "$DISPLAY" in
    *.*) screen0=$DISPLAY; screen1=${DISPLAY%.*}.1 ;;
    *) screen0=${DISPLAY}.0; screen1=${DISPLAY}.1 ;;
  esac
  timeout 8 import -display "$screen0" -window root "$OUT/${label}-top.png" \
    || timeout 8 xwd -display "$screen0" -root -silent | convert xwd:- "$OUT/${label}-top.png"
  if ! timeout 8 import -display "$screen1" -window root "$OUT/${label}-bottom.png"; then
    if ! timeout 8 xwd -display "$screen1" -root -silent | convert xwd:- "$OUT/${label}-bottom.png"; then
      convert -size 1024x768 'xc:rgb(0,0,0)' "$OUT/${label}-bottom.png"
    fi
  fi
}

capture() {
  name=$1
  data=$2
  proxy=$3
  delay=$4
  mode=$5
  xvfb-run -a -s '-screen 0 1024x768x24 -screen 1 1024x768x24' \
    sh -c 'export SDL_VIDEODRIVER=x11 SDL_RENDER_DRIVER=software WEREAD_WINDOWED=1
           export http_proxy="$1" https_proxy="$1"
           "$2" --data "$3" --font "$4" --platform banana ui >/tmp/weread-ui.log 2>&1 &
           pid=$!
           sleep "$5"
           sh "$6" grab-only "$7"
           if [ "$8" = qr ]; then
             xdotool key Return || true
             sleep 8
             sh "$6" grab-only "$7-qr"
           fi
           if [ "$8" = shelf ]; then
             xdotool key Right || true
             sleep 1
             sh "$6" grab-only "$7-next"
             xdotool key y || true
             sleep 1
             sh "$6" grab-only "$7-settings"
           fi
           kill "$pid" >/dev/null 2>&1 || true
           wait "$pid" || true
           echo "----- $7 -----"
           cat /tmp/weread-ui.log || true' \
    sh "$proxy" "$BIN" "$data" "$FONT" "$delay" "$0" "$name" "$mode"
}

# capture 的内层 sh "$0" 会再次执行本脚本。用第一个参数区分截图动作。
if [ "${1:-}" = grab-only ]; then
  shift
  grab "$1"
  exit 0
fi

SHELF=$(mktemp -d)
LOGIN=$(mktemp -d)
prepare_shelf "$SHELF"
capture shelf "$SHELF" "http://127.0.0.1:9" 5 shelf
capture login "$LOGIN" "" 12 qr
ls -lh "$OUT"
