# 香橙派无线开发手册

用 Windows 或 Ubuntu 电脑连接无屏 Orange Pi 5 Pro，查询 IP、登录 SSH、用 VS Code 写代码，或通过 VNC 查看板端桌面。板端示例使用厂商 Ubuntu 22.04 XFCE 镜像。

| 电脑系统 | 连接方式 | 操作入口 |
| --- | --- | --- |
| Ubuntu | 电脑开热点，或和板子共用手机热点 | [Linux 双击工具和配置说明](linux/README.md) |
| Windows | 电脑和板子共用手机热点 | [Windows 双击工具](windows)，配置步骤见下文 |

\n\n要让 Codex 或其他 AI 在任务中操作板子，请先看仓库根目录的 [AGENTS.md](AGENTS.md)。它说明 AI 如何使用 Windows 上已有的 `ssh opi` 配置、连接前如何核对设备，以及哪些操作需要先征求确认。\n\n首次给板子配网请看[无屏写卡说明](board/WIFI.md)。已经能登录的板子可直接[设置双热点优先级](linux/README.md#双热点配置)。

## 开源致谢 · Thanks

感谢 [@lakinduakash](https://github.com/lakinduakash) 和 [Linux WiFi Hotspot 的贡献者](https://github.com/lakinduakash/linux-wifi-hotspot/graphs/contributors) 持续维护 Linux 热点工具，也感谢 [@oblique](https://github.com/oblique) 开发了最初的 [create_ap](https://github.com/oblique/create_ap)。

本仓库的 [Linux 热点脚本](linux/hotspot.sh) 调用 [Linux WiFi Hotspot](https://github.com/lakinduakash/linux-wifi-hotspot) 维护的 `create_ap` 创建和关闭热点。本仓库提供双击入口、启动时的信道选择、租约查询和香橙派连接流程。上游工具单独下载，详见[依赖版本与许可](linux/README.md#热点工具来源与致谢)。

## Windows 快速开始

1. 开手机热点，让电脑连上。给板子通电，等手机里出现电脑和 orangepi5pro。
2. 打开解压后的 [windows 文件夹](windows)，按需双击下表中的一个文件。**不用按顺序运行。**
3. 用完退出窗口。要拔电时先在板端执行 sudo poweroff，确认关机后再拔。

| 想做什么 | 双击 | 看到什么算成功 |
| --- | --- | --- |
| 查 IP | [01-IP.cmd](windows/01-IP.cmd) | 第一行 wlan0 的 IPv4，忽略 /24 后缀 |
| 敲 Linux 命令 | [02-SSH.cmd](windows/02-SSH.cmd) | 出现板子的命令提示符，输入 hostname 验证，exit 退出 |
| 用 VS Code 写代码 | [03-VSCode.cmd](windows/03-VSCode.cmd) | 左下角显示 SSH: opi，文件来自板端 |
| 看图形桌面 | [04-VNC.cmd](windows/04-VNC.cmd) | RealVNC Viewer 打开，输入独立的 VNC 密码 |

> 第一次使用先完成下面的设置。脚本调用本机的 opi 别名，不会扫描整个热点，也不会改 Windows 网络共享、代理或 DNS。只下载脚本不会自动获得板子的访问权。

## 第一次配置

### 1　让电脑和板子见面

已联网可跳到第 2 步。刚烧好卡或需要换热点，先看 [无屏写卡说明](board/WIFI.md)。建议使用允许设备互访的 2.4 GHz WPA2 个人热点。无需启用 Windows 的移动热点。电脑使用手机流量上网时留意流量消耗。

手机的已连接设备列表里，找到 orangepi5pro。像 192.168.50.23 的是 IP，像 aa:bb:cc:dd:ee:ff 的是 MAC。手机只显示 MAC 时，在电脑 PowerShell 输入以下命令，用实际 MAC 替换示例。

~~~powershell
Get-NetNeighbor -InterfaceAlias WLAN | Where-Object LinkLayerAddress -eq 'AA-BB-CC-DD-EE-FF'
~~~

只有电脑已学到该地址时才会有结果。也可以试 ssh orangepi@orangepi5pro.local。若名称解析到代理虚拟地址、没有结果或设备被隔离，可通过板端终端、串口控制台或能显示租约的热点查找。板端运行 ip -br addr show wlan0。不要把手机网关或电脑 IP 填给 SSH。

### 2　首次登录并添加公钥

在 Windows PowerShell 输入下列命令。所有示例地址都要换成自己的。首次登录核对主机指纹，可在可信板端终端运行 ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub 比对相应密钥。使用板子的系统密码，登录后用 passwd 更换厂商默认密码。

~~~powershell
$board = Read-Host 'Orange Pi IPv4'
ssh "orangepi@$board"
~~~

在板端查看无线网卡的本地 IPv6，记下 fe80 开头的地址，去掉末尾的 /64。然后退出回到 Windows。

~~~bash
ip -6 -br addr show dev wlan0 scope link
exit
~~~

在同一 PowerShell 窗口执行。已有密钥可复用，遇到覆盖提示请取消。只复制 .pub 公钥，私钥永远留在电脑上。

~~~powershell
if (!(Test-Path "$HOME\.ssh\id_ed25519")) { ssh-keygen -t ed25519 }
Get-Content "$HOME\.ssh\id_ed25519.pub" | ssh "orangepi@$board" "umask 077; mkdir -p ~/.ssh; cat >> ~/.ssh/authorized_keys"
ssh "orangepi@$board" hostname
Get-NetAdapter | Format-Table Name,Status,ifIndex
notepad "$HOME\.ssh\config"
~~~

### 3　让 ssh opi 代替每次输入 IP

在 config 中新增下面这段，放在通配的 Host * 之前。已有 opi 就编辑原段，别重复添加。保存文件名为 config，无 .txt 后缀。

~~~sshconfig
Host opi
    HostName fe80::1234:5678:9abc:def0%%12
    User orangepi
    HostKeyAlias 192.168.50.23
    StrictHostKeyChecking yes
    ConnectTimeout 8
    ServerAliveInterval 15
    ServerAliveCountMax 4
~~~

- HostName 的前半段换成板子实测的 fe80 地址。两个百分号后面的 12 换成电脑正在使用的 Wi-Fi 网卡 ifIndex。直接在命令行写地址时只用一个百分号。
- HostKeyAlias 填第 2 步已验证并保存主机密钥的 IPv4。它用来查找信任记录，实际连接走 HostName。以后 IPv4 改变也保留这一项。
- 没有本地 IPv6 时，HostName 可以先填当前 IPv4，去掉百分号和编号。此时热点换地址后需要更新 HostName。

在 Windows 验证：

~~~powershell
ssh -G opi | Select-String 'hostname |hostkeyalias '
ssh opi hostname
~~~

**为什么可行？** opi 是通讯录里的名字。IPv4 可能随热点租约变化，链路本地 IPv6 通常能在同一无线网卡上保持稳定。它只在同一条本地链路有效。01-IP 是先通过 SSH 登录，再请板子报告 IPv4。若重装系统、更换网卡或本地地址变化，要重新核对。不要忽略主机密钥变化警告。

### 4　VS Code 远程开发

在要用的 VS Code 配置文件里安装微软的 Remote - SSH，按 F1，选择 Remote-SSH: Connect to Host，选 opi，再选 Linux。打开 /home/orangepi 或项目子目录。首次可能需要联网下载 VS Code Server。左下角选关闭远程连接即可退出。

03 脚本使用默认窗口配置。如果你将插件只装在其他配置中，可以先切换配置再手动连接，或在脚本的 code.cmd 后加入 --profile "你的配置名"。若命令找不到，检查 Windows PATH 中是否有 VS Code 的 bin 目录。

### 5　VNC 共享原生桌面（可选）

这里只共享已运行的 X11 桌面。不会另起 XRDP 图形会话。先在板端检查显示器，即使没接 HDMI，也要能看到当前分辨率。

~~~bash
DISPLAY=:0 xdpyinfo | grep dimensions
sudo apt update
sudo apt install x11vnc
mkdir -p ~/.local/opt/opi-vnc
exit
~~~

已配置好本地 x11vnc 的设备不用重复安装。以下命令在 Windows 项目根目录运行，会复制启动脚本，已有自定义文件先备份。

~~~powershell
scp .\board\start.sh opi:.local/opt/opi-vnc/start.sh
~~~

电脑安装 RealVNC Viewer。脚本默认在 C:\Program Files\RealVNC\VNC Viewer 下寻找 vncviewer.exe，路径不同请修改 04。第一次双击 04，设置独立的 8 位 VNC 密码，不要复用 Linux 密码。板端凭据文件请保密。

连接路径为 Viewer → 电脑 127.0.0.1:15905 → SSH 隧道 → 板端 127.0.0.1:5905 → XFCE。窗口打开时保留终端。如果未自动弹出，在出现 PORT=5905 后 90 秒内把 127.0.0.1::15905 填入 Viewer。只在受信任的本机回环隧道内使用这种传统 VNC 认证，不要向公网或局域网开放 VNC 端口。用完先关 Viewer，再关终端。

## 连不上时按这个顺序查

| 症状 | 优先检查 |
| --- | --- |
| 手机里只有电脑 | 板子供电、天线、热点名、密码和频段 |
| 两台都在线，SSH 超时 | 热点是否隔离客户端、网卡 ifIndex、本地 IPv6 是否已变 |
| Permission denied | 用户名和公钥。密钥有口令时需要输入口令或使用 SSH Agent |
| SSH 正常但看不到桌面 | 检查 :0 是否存在，当前用户是否拥有该 X11 会话及 ~/.Xauthority |
| VNC 端口占用 | 先关闭上一个 Viewer 和本工具的终端，等会话退出 |
| 手机重启后地址变了 | 先试 ssh opi，再用 01 查询；不必重配整张卡 |

本仓库只放通用模板，不含个人 Wi-Fi 密码、设备密钥或安装包。可参考 [Remote-SSH 官方说明](https://code.visualstudio.com/docs/remote/ssh) 和 [NetworkManager 配置文件说明](https://networkmanager.dev/docs/api/latest/nm-settings-keyfile.html)。
