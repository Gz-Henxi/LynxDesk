<p align="center">
  <img src="docs/logo.png" width="112" alt="LynxDesk">
</p>

<h1 align="center">LynxDesk</h1>

<p align="center">
  <b>Low-latency remote desktop for Windows · direct peer-to-peer, no servers in between</b>
</p>

<p align="center">
  <a href="https://github.com/Gz-Henxi/LynxDesk/releases/latest"><img src="https://img.shields.io/github/v/release/Gz-Henxi/LynxDesk?label=download&color=2EC9D6" alt="Download"></a>
  <a href="https://github.com/Gz-Henxi/LynxDesk/releases"><img src="https://img.shields.io/github/downloads/Gz-Henxi/LynxDesk/total?label=downloads" alt="Downloads"></a>
  <a href="https://github.com/Gz-Henxi/LynxDesk/actions/workflows/build.yml"><img src="https://github.com/Gz-Henxi/LynxDesk/actions/workflows/build.yml/badge.svg" alt="Build"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/Gz-Henxi/LynxDesk" alt="License"></a>
  <img src="https://img.shields.io/badge/Windows-10%20%7C%2011-0078D6" alt="Windows 10 | 11">
</p>

<p align="center">
  <b>English</b> · <a href="README.zh-CN.md">简体中文</a>
</p>

<p align="center">
  <a href="#quick-start">Quick start</a> ·
  <a href="#features">Features</a> ·
  <a href="#faq">FAQ</a> ·
  <a href="#building-from-source">Building</a> ·
  <a href="#security">Security</a> ·
  <a href="CONTRIBUTING.md">Contributing</a>
</p>

<p align="center">
  <img src="docs/screenshot-main.png" width="640" alt="LynxDesk main window">
</p>

LynxDesk lets you use another Windows PC from your own. If both PCs are on the same LAN, or in the same overlay network (Tailscale, ZeroTier, EasyTier, Radmin VPN, …), they connect to each other directly:

- **No account, no relay server**: the picture, sound, keyboard and mouse travel only between the two machines, never through a third party.
- **Low latency**: GPU hardware encoding and decoding over UDP, with a bitrate that adapts to the link. Good for everyday work, and for games too.
- **Ready to run**: unzip and start, nothing to install. Connect with a 9-digit device code and a password instead of an IP address.

> LynxDesk was called **BlinkDesk** up to version 1.0.1 and was renamed in 1.0.2. When you replace an older version on the same PC, your settings and password are kept.

> **Note:** the user interface and the [user guide](docs/使用说明.md) are in Chinese for now. The steps below, with the English names of the buttons, are enough to get connected.

## Quick start

1. Download `LynxDesk-<version>-win64-….zip` from [Releases](https://github.com/Gz-Henxi/LynxDesk/releases/latest) and extract it to a local disk on both PCs.
2. **On the PC to be controlled**: run `LynxDesk.exe`, click **让别人控制我** (Let others control me), then **开始被控** (Start). Note the 9-digit device code and the password it shows.
3. **On the controlling PC**: run `LynxDesk.exe`, click **控制别的电脑** (Control another PC), enter the device code and the password, and click **连接** (Connect).

> [!NOTE]
> If the controlled PC has **no NVIDIA GPU** (AMD or Intel graphics), you need to add the OpenH264 DLL yourself: download `openh264-2.4.1-win64.dll.bz2` from the Cisco link on the [OpenH264 releases page](https://github.com/cisco/openh264/releases), extract it with 7-Zip, and put `openh264-2.4.1-win64.dll` next to `LynxDesk.exe`. The controlling PC does not need it. See [Known limitations](#known-limitations) for why.

## Features

| | Feature | Details |
|---|---|---|
| 🖥️ | **Low-latency video** | DXGI Desktop Duplication capture → NVENC hardware encoding → UDP → Media Foundation hardware decoding → D3D11 rendering; the bitrate adapts to the link |
| 🗂️ | **Multiple monitors** | One tab per remote monitor, and a tab can be dragged out into its own window. Add a virtual monitor to the remote PC (Parsec VDD driver, downloaded and installed automatically) |
| 🎮 | **Game mode** | When a remote program locks or hides the cursor (typically a game), switches to relative mouse input and keeps the cursor inside the picture. Toggle by hand with Ctrl+Alt+G |
| 🔊 | **Audio** | The remote PC's sound is streamed losslessly. Mute the remote speakers and still hear it on your side |
| 📋 | **Clipboard and files** | Text, images and files in both directions. Drag files into the remote window, or drag them out of it straight into a local folder |
| 🕶️ | **Privacy screen** | Blanks the remote monitor while you are in control, so people next to it cannot see what you do |
| 🔁 | **Unattended access** | Runs as a Windows service: the PC is reachable right after boot, including the sign-in screen and UAC prompts |
| ⌨️ | **Custom shortcuts** | Full screen, switching monitors, game mode, disconnect and more can be mapped to the keys you prefer |
| 🔒 | **Encryption** | CPace password handshake (the password never goes over the network) plus per-packet XChaCha20-Poly1305. Wrong passwords trigger a lockout |

<p align="center">
  <img src="docs/screenshot-tabs.png" alt="Tab bar of the remote window: monitor tabs, audio, privacy screen, game mode">
</p>

## FAQ

<details>
<summary><b>Can I connect when the two PCs are not on the same LAN?</b></summary>

Yes, as long as the two PCs can reach each other directly. The easiest way is to install the same overlay network tool on both (Tailscale, ZeroTier, EasyTier, Radmin VPN, …) and then follow the quick start. LynxDesk has no relay server, so it cannot connect two PCs that cannot reach each other at all.
</details>

<details>
<summary><b>Windows says "Windows protected your PC". What do I do?</b></summary>

The program is not code-signed yet, and Windows SmartScreen warns about programs it has not seen before. Click **More info → Run anyway**.
</details>

<details>
<summary><b>The picture stays black, or I get "对方电脑出不了画面" (the other PC cannot produce a picture).</b></summary>

Most likely the controlled PC has no NVIDIA GPU and the OpenH264 DLL is missing. Add the DLL as described under the quick start, then click **开始被控** (Start) again on the controlled PC.
</details>

<details>
<summary><b>Can the controlled PC be reachable right after boot, before anyone signs in?</b></summary>

Yes. On the controlled PC, turn on **开机自动启动** (Start with Windows). LynxDesk then runs as a Windows service and can be reached at the sign-in screen. If you connect over **Tailscale**, also turn on **Run unattended** in the Tailscale tray menu on that PC — otherwise Tailscale only comes online after someone signs in. Details are in the [user guide](docs/使用说明.md) (Chinese).
</details>

<details>
<summary><b>Is it safe? Can strangers connect to my PC?</b></summary>

Access depends only on the connection password. The password itself never goes over the network, everything after the handshake is encrypted, and too many wrong guesses trigger a lockout. To accept only PCs on your LAN, turn on the LAN-only setting described under [Security](#security).
</details>

## Building from source

Requires Visual Studio 2022 or Build Tools 2022 with the "Desktop development with C++" workload (includes the Windows SDK, CMake and Ninja).

```powershell
git clone https://github.com/Gz-Henxi/LynxDesk.git
cd LynxDesk
scripts\build.cmd                                                # output: build\release\bin
build\release\bin\rc-tests.exe                                   # unit tests
powershell -ExecutionPolicy Bypass -File scripts\package.ps1 -NoOpenH264   # zip into dist\
```

The OpenH264 DLL is not in the repository, and the project builds without it. To test a controlled PC without an NVIDIA GPU, get the DLL as described in the quick start and put it in `third_party\openh264\bin\` (SHA-256 `081b0c081480d177cbfddfbc90b1613640e702f875897b30d8de195cde73dd34`); the build copies it to the output folder.

<details>
<summary><b>Code layout</b></summary>

| Folder | Contents |
|---|---|
| `app/` | `LynxDesk.exe`: the GUI. Starts the host / client, device-code lookup, connection history, Windows service setup |
| `host/` | `rc-host.exe`: the controlled side (capture, encoding, input injection, audio, virtual monitor, firewall check, service) |
| `client/` | `rc-client.exe`: the controlling side (decoding, rendering, tab bar, input forwarding, audio playback) |
| `common/` | Shared by both sides: reliable transport, encrypted channel, device code and password, clipboard and file transfer, logging, version |
| `protocol/` | Wire format `rc_wire.h`, documented in [docs/protocol.md](docs/protocol.md) (Chinese) |
| `tests/` | Unit tests (no third-party framework) |
| `third_party/` | Monocypher, NVENC headers, OpenH264 headers, see [third_party/README.md](third_party/README.md) |

Source comments and log messages are in Chinese.
</details>

## Security

- Whether a peer may connect depends only on the connection password, not on its network address (the same approach as RustDesk). Five wrong passwords from one address within a minute lock that address for a minute; 30 wrong passwords in total within a minute pause all attempts for a minute.
- If the controlled PC has a public IP or a port forward (UDP 47800 and up), anyone on the Internet can try passwords. To prevent this, add `only_local=1` under `[security]` in `%ProgramData%\RemoteControl\host.ini`; then only addresses on the LAN and on the PC's own network adapters' subnets are accepted.
- Device discovery (finding a PC by its device code) is not encrypted: it reveals the device code and computer name to devices on the same network. Everything after the password handshake is encrypted.
- Please report vulnerabilities privately as described in [SECURITY.md](SECURITY.md), not in a public issue.

## Known limitations

- **No relay server**: the two PCs must be able to reach each other directly (same LAN, or same overlay network).
- **OpenH264**: Cisco pays the H.264 patent royalties for users only if the DLL is downloaded separately from Cisco onto the user's PC, so the release does not include it. A controlled PC without an NVIDIA GPU needs it added by hand (see the quick start). A future version will download it from Cisco automatically.
- Windows only; the interface is Chinese only.

## Contributing

Issues and pull requests are welcome; please read [CONTRIBUTING.md](CONTRIBUTING.md) first (Chinese, but English issues and PRs are fine). Changes between versions are listed in [CHANGELOG.md](CHANGELOG.md).

If LynxDesk is useful to you, a ⭐ star helps a lot.

## Acknowledgements

- [Monocypher](https://monocypher.org): cryptography library
- [OpenH264](https://github.com/cisco/openh264): Cisco's H.264 codec
- [nv-codec-headers](https://github.com/FFmpeg/nv-codec-headers): NVENC headers
- [parsec-vdd](https://github.com/nomi-san/parsec-vdd): reference for the Parsec virtual display driver interface
- [RustDesk](https://github.com/rustdesk/rustdesk) and [CrossDesk](https://github.com/kunkundi/crossdesk): their approaches informed our feature and security design

## License

[MIT License](LICENSE). Licenses of third-party components: [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
