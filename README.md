# macOS Proxy Launcher

用指定的 HTTP(S) 代理启动 ChatGPT macOS 客户端。工具沿用你已运行的代理服务，无需修改 macOS 系统代理。

需要 macOS、ChatGPT 桌面端和 Xcode Command Line Tools。

1. 启动自己的代理，并退出已经运行的 ChatGPT。
2. 在终端编译和运行，将 `HOST` 和 `PORT` 换成自己的代理地址和端口。

```sh
xcrun clang -fobjc-arc -framework AppKit launcher.m -o proxy-launcher
./proxy-launcher 'http://HOST:PORT'
```

默认从 `/Applications/ChatGPT.app` 启动。如安装在其他位置，可把实际的 `.app` 路径作为第二个参数传入。代理地址应省略用户名和密码。
