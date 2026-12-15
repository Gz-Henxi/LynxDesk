<p align="center">
  <img src="docs/logo.png" width="112" alt="LynxDesk">
</p>

<h1 align="center">LynxDesk</h1>

<p align="center">
  <b>低延迟的 Windows 远程桌面 · 点对点直连，不经过任何服务器</b>
</p>

<p align="center">
  <a href="https://github.com/Gz-Henxi/LynxDesk/releases/latest"><img src="https://img.shields.io/github/v/release/Gz-Henxi/LynxDesk?label=%E4%B8%8B%E8%BD%BD&color=2EC9D6" alt="下载"></a>
  <a href="https://github.com/Gz-Henxi/LynxDesk/releases"><img src="https://img.shields.io/github/downloads/Gz-Henxi/LynxDesk/total?label=%E4%B8%8B%E8%BD%BD%E9%87%8F" alt="下载量"></a>
  <a href="https://github.com/Gz-Henxi/LynxDesk/actions/workflows/build.yml"><img src="https://github.com/Gz-Henxi/LynxDesk/actions/workflows/build.yml/badge.svg" alt="编译"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/Gz-Henxi/LynxDesk" alt="许可"></a>
  <img src="https://img.shields.io/badge/Windows-10%20%7C%2011-0078D6" alt="Windows 10 | 11">
</p>

<p align="center">
  <a href="README.md">English</a> · <b>简体中文</b>
</p>

<p align="center">
  <a href="#快速开始">快速开始</a> ·
  <a href="#功能">功能</a> ·
  <a href="docs/使用说明.md">使用说明</a> ·
  <a href="#常见问题">常见问题</a> ·
  <a href="#从源码编译">编译</a> ·
  <a href="#安全">安全</a>
</p>

<p align="center">
  <img src="docs/screenshot-main.png" width="640" alt="LynxDesk 主窗口">
</p>

LynxDesk 让你在自己的电脑上操作另一台 Windows 电脑。两台电脑在同一个局域网，或在同一个组网工具（Tailscale、ZeroTier、EasyTier、Radmin VPN、蒲公英……）里，就能直接连上：

- **不用注册账号，不用中转服务器**：画面、声音、键鼠只在两台电脑之间走，不经过任何第三方。
- **低延迟**：显卡硬件编解码 + UDP 传输，码率随线路自动调整，日常办公和玩游戏都能用。
- **开箱即用**：解压就能运行，不用安装；用 9 位设备码 + 密码连接，不用记 IP。

> 以前叫 **BlinkDesk**（1.0.1 及更早的版本），从 1.0.2 起改名为 LynxDesk。同一台电脑上换成新版本，设置和密码都还在。

## 快速开始

1. 到 [Releases](https://github.com/Gz-Henxi/LynxDesk/releases/latest) 下载 `LynxDesk-<版本>-win64-….zip`，两台电脑都解压到本机硬盘。
2. **被控的那台**：双击 `LynxDesk.exe`，点「让别人控制我」→「开始被控」，记下界面上的 9 位设备码和密码。
3. **控制的那台**：双击 `LynxDesk.exe`，点「控制别的电脑」，填设备码和密码，点「连接」。

详细步骤（开机自动被控、用组网工具跨网连接等）见 **[使用说明](docs/使用说明.md)**。

> [!NOTE]
> 被控端**没有 NVIDIA 显卡**（AMD、Intel 核显）时，要自己放一个 OpenH264 的 DLL：按 [OpenH264 发布页](https://github.com/cisco/openh264/releases) 里 Cisco 的下载地址下载 `openh264-2.4.1-win64.dll.bz2`，用 7-Zip 解压，把 `openh264-2.4.1-win64.dll` 放到 `LynxDesk.exe` 旁边。控制端不需要。原因见[已知问题](#已知问题)。

## 功能

| | 功能 | 说明 |
|---|---|---|
| 🖥️ | **低延迟画面** | DXGI 桌面复制采集 → NVENC 硬件编码 → UDP → Media Foundation 硬件解码 → D3D11 渲染，码率按线路自动调整 |
| 🗂️ | **多屏** | 对方每块屏一个标签，可以拖成单独的窗口；能给对方新加一块虚拟屏（Parsec VDD 驱动，自动下载安装） |
| 🎮 | **游戏模式** | 对方程序锁住或隐藏光标时（一般是游戏）自动改用相对鼠标，光标锁在画面里；Ctrl+Alt+G 手动切换 |
| 🔊 | **声音** | 对方电脑的声音无损传过来；可以让对方电脑静音，你这边照样听 |
| 📋 | **剪贴板和文件** | 文字、图片、文件双向复制粘贴；把文件拖进远程窗口，或从远程窗口直接拖到本机文件夹 |
| 🕶️ | **隐私屏** | 控制时让对方的屏幕变黑，旁边的人看不到你在做什么 |
| 🔁 | **无人值守** | 以系统服务方式运行，开机就能连，能操作登录界面和管理员弹窗 |
| ⌨️ | **自定义快捷键** | 全屏、切换屏幕、游戏模式、断开连接等操作都能改成自己习惯的按键 |
| 🔒 | **加密** | CPace 密码握手（密码不在网上传）+ 逐包 XChaCha20-Poly1305 加密；输错密码会锁定 |

<p align="center">
  <img src="docs/screenshot-tabs.png" alt="控制窗口的标签栏：多屏标签、声音、隐私屏、游戏模式">
</p>

## 常见问题

<details>
<summary><b>两台电脑不在同一个局域网，能连吗？</b></summary>

可以，但两台电脑要能直接互相连通。最简单的办法是两台都装同一个组网工具（Tailscale、ZeroTier、EasyTier、Radmin VPN、蒲公英等），装好后按「快速开始」的步骤连。LynxDesk 没有中转服务器，两台电脑之间完全不通时连不上。
</details>

<details>
<summary><b>Windows 提示「Windows 已保护你的电脑」怎么办？</b></summary>

程序还没有数字签名，Windows 对没见过的程序会这样提示。点「更多信息」→「仍要运行」即可。
</details>

<details>
<summary><b>连上了但是黑屏，或者提示「对方电脑出不了画面」？</b></summary>

多半是被控那台没有 NVIDIA 显卡，又没放 OpenH264 的 DLL。按「快速开始」下面的提示放好 DLL，在被控那台重新点「开始被控」。
</details>

<details>
<summary><b>想让被控电脑开机就能连，不用先登录？</b></summary>

在被控那台打开「开机自动启动」，它会以系统服务方式运行，开机后停在登录界面也能连。用 Tailscale 跨网连接的话，还要在那台电脑的 Tailscale 托盘菜单里打开「Run unattended」，否则 Tailscale 要等有人登录才联网。详见[使用说明](docs/使用说明.md)。
</details>

<details>
<summary><b>安全吗？陌生人能连我的电脑吗？</b></summary>

能不能连只看连接密码，密码本身不在网上传，连上后所有数据都加密，输错太多次会锁定。只想让局域网里的电脑连，可以在配置里打开「只接受局域网」，见下面的[安全](#安全)。
</details>

更多问题见[使用说明](docs/使用说明.md)里的「常见问题」。

## 从源码编译

需要 Visual Studio 2022 或 Build Tools 2022（勾选「使用 C++ 的桌面开发」，里面带 Windows SDK、CMake、Ninja）。

```powershell
git clone https://github.com/Gz-Henxi/LynxDesk.git
cd LynxDesk
scripts\build.cmd                                                # 输出到 build\release\bin
build\release\bin\rc-tests.exe                                   # 单元测试
powershell -ExecutionPolicy Bypass -File scripts\package.ps1 -NoOpenH264   # 打 zip 到 dist\
```

OpenH264 的 DLL 不在仓库里，没有它也能编译。要测试没有 NVIDIA 显卡的被控端，就按上面的方法拿到 DLL，放到 `third_party\openh264\bin\`（SHA-256 `081b0c081480d177cbfddfbc90b1613640e702f875897b30d8de195cde73dd34`），编译时会自动拷到输出目录。

<details>
<summary><b>代码结构</b></summary>

| 目录 | 内容 |
|---|---|
| `app/` | `LynxDesk.exe`：图形界面，启动被控端 / 控制端、设备码查找、连接记录、系统服务安装 |
| `host/` | `rc-host.exe`：被控端（采集、编码、键鼠注入、声音、虚拟屏、防火墙检查、系统服务） |
| `client/` | `rc-client.exe`：控制端（解码、渲染、标签栏、键鼠转发、声音播放） |
| `common/` | 两端共用：可靠传输、加密通道、设备码与密码、剪贴板和文件传输、日志、版本号 |
| `protocol/` | 线上格式 `rc_wire.h`，说明见 [docs/protocol.md](docs/protocol.md) |
| `tests/` | 单元测试（无第三方框架） |
| `third_party/` | Monocypher、NVENC 头文件、OpenH264 头文件，见 [third_party/README.md](third_party/README.md) |
</details>

## 安全

- 能不能连只看连接密码，不按对方的网络地址拦（和 RustDesk 的做法一样）。同一个地址 1 分钟内输错 5 次锁 1 分钟，所有地址合计输错 30 次全部暂停 1 分钟。
- 被控电脑如果直接有公网 IP 或做了端口映射（UDP 47800 起），外网的人可以来试密码。不想这样：在 `%ProgramData%\RemoteControl\host.ini` 里加 `[security]` 下的 `only_local=1`，只接受局域网和本机网卡网段里的地址。
- 按设备码查找电脑（局域网里的查找）不加密，同一个网络里的设备能看到设备码和电脑名；密码握手之后的所有内容都加密。
- 发现安全问题请按 [SECURITY.md](SECURITY.md) 私下报告，不要公开提 Issue。

## 已知问题

- **没有中转服务器**：两台电脑必须能直接互相连通（同一个局域网，或同一个组网工具）。
- **OpenH264**：Cisco 替用户付 H.264 专利费的条件之一，是 DLL 由用户的电脑单独从 Cisco 下载，所以发布包不带它，没有 NVIDIA 显卡的被控端要自己放（见「快速开始」）。以后会改成程序自动从 Cisco 下载。
- 只支持 Windows；界面只有中文。

## 参与贡献

欢迎提 Issue 和 Pull Request，先看 [CONTRIBUTING.md](CONTRIBUTING.md)。版本变化见 [CHANGELOG.md](CHANGELOG.md)。

如果 LynxDesk 对你有用，点个 ⭐ Star 就是最大的支持。

## 致谢

- [Monocypher](https://monocypher.org)：加密算法库
- [OpenH264](https://github.com/cisco/openh264)：Cisco 的 H.264 编码器
- [nv-codec-headers](https://github.com/FFmpeg/nv-codec-headers)：NVENC 头文件
- [parsec-vdd](https://github.com/nomi-san/parsec-vdd)：Parsec 虚拟显示器驱动的接口参考
- [RustDesk](https://github.com/rustdesk/rustdesk)、[CrossDesk](https://github.com/kunkundi/crossdesk)：做功能和安全设计时参考了它们的做法

## 许可

[MIT License](LICENSE)。第三方组件的许可见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。
