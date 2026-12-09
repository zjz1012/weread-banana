# 微信读书 BananaOS 版

这是 [Lin0u0/TrimUI-WeRead](https://github.com/Lin0u0/TrimUI-WeRead) 的移植，许可证仍是上游的 MIT。阅读核心没有改：登录、拉取 `window.__NUXT__`、抽出正文、分页、把进度同步回微信读书。

本仓库不在 BananaLinux 里。BananaOS 只负责把程序放在 TF 卡 `/data` 上跑。

## 和 TrimUI 包的差别

- 编译目标是 `make banana`，链接系统的 libcurl、SDL2、SDL2_ttf、SDL2_image，不用 TrimUI SDK。
- 启动参数是 `--platform banana`。Brick 的震动、亮度和专用按键映射不会打开。
- 登录 cookie、书架和阅读位置写在 `/data/weread`。
- 正文字体用 BananaOS 自带的像素字体。
- 窗口仍是上游的 1024×768。RG DS Plus 一块屏就是这个尺寸。普通 RG DS 是 640×480，画面会被缩小。
- 只有一个窗口，占一块屏。

## 放到掌机上

1. 把 `weread`、`lib/`、`assets/` 放到 `/data/weread/`。
2. 把 `packaging/banana/WeRead.sh` 复制到 `/data/roms/ports/WeRead.sh`。
3. 在 Ports 里打开微信读书，用手机微信读书扫二维码。

登录请求很小，1GB 内存的掌机可以登录。不要和大型模拟器同时开。
