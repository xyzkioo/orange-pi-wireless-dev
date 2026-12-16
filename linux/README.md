# Ubuntu 电脑无线连接 Orange Pi 5 Pro

适用于 Ubuntu 22.04 电脑和厂商 Jammy XFCE 镜像。以下电脑命令在本仓库的 **linux 文件夹**内运行。板端命令在登录香橙派后执行。刚烧卡还没配网，先看[无屏写卡](../board/WIFI.md)。

## 双击启动

Ubuntu x86-64 下，在当前文件夹双击**没有 .sh 后缀**的文件。首次使用先按下文配置 opi 和所需依赖。窗口结束后按回车关闭。

| 双击入口 | 动作 |
| --- | --- |
| 01-查询IP | 有 ap0 时显示本地租约及邻居，否则通过 SSH 查板端地址 |
| 02-SSH登录 | 打开板端终端，按提示输入板端密码 |
| 03-VSCode | 用 Remote - SSH 打开板端主目录 |
| 04-VNC桌面 | 创建隧道并在就绪后启动 TigerVNC |
| 05-开启热点 | 自动选择唯一无线接口，多接口时提示选择 |
| 06-关闭热点 | 停止 ap0，板端连接会断开 |
| 07-热点状态 | 检查热点接口与连接信息 |

可执行入口使用 GNOME Terminal，按自身位置查找 src/run.sh。请保留编号并整体移动目录。建议用 Git 克隆以保留执行权限。若解压后无法双击，在本目录运行 `bash src/build.sh` 用 GCC 从源码重建。其他架构同样需本地编译。已有原版热点工具时，可在此目录手动建立名为 .local-hotspot 的目录软链接，指向含 opi-hotspot.sh 和 opi-stop.sh 的可信工具目录。05–07 会优先使用它。移动后检查软链接是否仍有效。

## 终端方式

先开热点，再给板子通电。已配置 SSH 别名后，按需要选一个脚本。

| 电脑终端命令 | 用途 |
| --- | --- |
| `bash 01-IP.sh local` | 读电脑 create_ap 热点的 DHCP 租约，不需要 SSH |
| `bash 01-IP.sh` | 通过 SSH 查询板端 wlan0 当前 IPv4 |
| `bash 02-SSH.sh` | 登录板子，输入 `exit` 退出 |
| `bash 03-VSCode.sh` | 打开板端 /home/orangepi |
| `bash 04-VNC.sh` | 启动 SSH 隧道和板端桌面共享 |

## 热点工具来源与致谢

感谢 [@lakinduakash](https://github.com/lakinduakash) 和 [Linux WiFi Hotspot](https://github.com/lakinduakash/linux-wifi-hotspot) 的所有贡献者，以及最初开发 [create_ap](https://github.com/oblique/create_ap) 的 [@oblique](https://github.com/oblique)。他们的工作让我们能在支持并发的无线网卡上，一边连接 Wi-Fi，一边为香橙派提供局域网。

本仓库的 [hotspot.sh](hotspot.sh) 选择信道并传入参数。创建虚拟接口、调用 hostapd 与 dnsmasq、停止热点和清理接口由上游 [create_ap 源码](https://github.com/lakinduakash/linux-wifi-hotspot/blob/ad674da91d971448cce577e578de8a74047738b1/src/scripts/create_ap) 实现。下文固定使用提交 `ad674da`，上游代码及许可见该版本的 [LICENSE](https://github.com/lakinduakash/linux-wifi-hotspot/blob/ad674da91d971448cce577e578de8a74047738b1/LICENSE)。

仅在电脑上开热点时需要这项依赖。使用手机热点时，直接跳到[首次 SSH 登录](#首次-ssh-登录)。

## 选择一种联网方式

**共用手机热点。** 手机开 2.4 GHz WPA2 个人热点，允许设备互访。电脑和板子加入同一热点。在手机已连接设备中找 orangepi5pro。电脑端也可试 `getent ahostsv4 orangepi5pro.local` 或 `ip neigh`，后者只列出已发现的邻居。使用手机数据可能产生流量费用。

**Ubuntu 电脑开热点。** 电脑可以继续连接原 Wi-Fi。板子通过独立局域网连接电脑，不共享互联网。只需第一次安装依赖并下载 [linux-wifi-hotspot](https://github.com/lakinduakash/linux-wifi-hotspot)。脚本会以管理员权限调用该项目，请先核对来源和固定版本。

~~~bash
sudo apt update
sudo apt install git iw hostapd dnsmasq-base iptables iproute2 procps python3 openssh-client
git clone https://github.com/lakinduakash/linux-wifi-hotspot.git
git -C linux-wifi-hotspot checkout --detach ad674da91d971448cce577e578de8a74047738b1
iw dev
iw list | grep -A 12 'valid interface combinations'
~~~

检查同一组是否允许 managed 和 AP 同时存在。将下面的 wlp2s0 换成电脑上 type managed 的接口名。若已有同名热点在运行，请直接使用现有热点。确保 192.168.78.0/24 与现有网络不冲突。

~~~bash
bash hotspot.sh start wlp2s0
~~~

默认名称 OPi-Lab。名称 1–32 位，密码 8–63 位，仅用英文字母、数字、下划线和短横线。按提示输入，保持窗口打开。看到 AP-ENABLED 后用手机确认能搜到。另开终端运行以下命令。

~~~bash
bash hotspot.sh status
bash 01-IP.sh local
sudo journalctl -b -t dnsmasq-dhcp -n 20
~~~

电脑是 192.168.78.1。按设备名或 MAC 核对板子地址，旧租约可能仍在。结束 SSH 后回原窗口按 Ctrl+C。也可在本工具创建的 ap0 仍运行时用 `bash hotspot.sh stop`，再以 `ip link show ap0` 确认接口消失。

### 同一网卡兼顾联网和热点

启动时若电脑已连 2.4 GHz，脚本跟随当前信道。其他情况使用 2.4 GHz 信道 6。运行期间不自动换信道。MT7922 实测曾出现电脑信道 8、热点信道 6 时手机搜不到，重开为同信道后恢复。驱动声明支持并发也要实测。若网卡只支持单信道，先让电脑连 2.4 GHz，或使用手机热点。

## 首次 SSH 登录

用实际板端地址替换示例。首次信任前，在可信板端终端用 `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub` 核对相应指纹。使用板端账户密码。若仍是出厂密码，登录后用 `passwd` 修改。

~~~bash
read -rp '板子 IPv4 地址：' board
ip route get "$board"
ssh "orangepi@$board"
~~~

板端执行以下命令，记下 wlan0 的 fe80 地址，去掉 /64。首次用电脑热点时路由应走 ap0，共用手机时走电脑的无线接口。若路由走代理隧道，先核对实际网段及代理的局域网设置。

~~~bash
hostname
ip -br addr show wlan0
ip -6 -br addr show dev wlan0 scope link
exit
~~~

回到原电脑终端，已有 SSH 密钥可以复用。只复制公钥。

~~~bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh
test -e ~/.ssh/id_ed25519 || ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519
ssh-copy-id -i ~/.ssh/id_ed25519.pub "orangepi@$board"
nano ~/.ssh/config
~~~

把以下内容放在 Host * 之前。已有 opi 就编辑原段。将两处示例地址都换成刚才已验证的 IPv4。

~~~sshconfig
Host opi
    HostName 192.168.78.23
    HostKeyAlias 192.168.78.23
    User orangepi
    StrictHostKeyChecking yes
    ConnectTimeout 8
    ServerAliveInterval 15
    ServerAliveCountMax 4
~~~

若 IPv4 经常变化且板子有稳定的链路本地 IPv6，可仅把 HostName 改为类似 `fe80::1234:5678:9abc:def0%%ap0`。共用手机时把 ap0 换为电脑无线接口名。SSH 配置里用两个百分号，命令行直接写地址时用一个。HostKeyAlias 保留首次验证过的地址。换网络后重新确认地址及接口。遇到密钥变化警告先核对板子身份。

~~~bash
chmod 600 ~/.ssh/config
ssh -G opi | grep -E '^(hostname|hostkeyalias) '
ssh opi hostname
~~~

## 双热点配置

在板端运行。先检查连接名，已有配置时直接修改，不要重复添加。下面假设电脑热点连接名为 OPi-Lab，手机连接名为 MyPhone。连接名可能与 Wi-Fi 名称不同。

~~~bash
nmcli -f NAME,TYPE,AUTOCONNECT,AUTOCONNECT-PRIORITY connection show
nmcli -f SSID,CHAN,SIGNAL,SECURITY device wifi list
~~~

若缺少电脑热点配置，用下面的“编辑连接 → 添加 → Wi-Fi”填写连接名、SSID 和 WPA2 个人密码，勾选自动连接后保存退出。手机配置缺失时也可这样添加。

~~~bash
sudo nmtui
~~~

两个配置都存在后，在板端执行。请先把 MyPhone 换成实际手机连接名。

~~~bash
sudo nmcli con modify 'OPi-Lab' connection.autoconnect yes connection.autoconnect-priority 999 connection.autoconnect-retries 2
sudo nmcli con modify 'MyPhone' connection.autoconnect yes connection.autoconnect-priority 998 connection.autoconnect-retries 2
nmcli -f NAME,AUTOCONNECT,AUTOCONNECT-PRIORITY con show
~~~

[NetworkManager](https://networkmanager.dev/docs/api/latest/nm-settings-nmcli.html) 在开机或断线时优先选择可用的高优先级网络。已经连上手机后，电脑热点晚开不会主动抢占连接。需要测试时先保存工作，保持两个热点都开着，在板端执行 `sudo reboot`。SSH 将断开。观察电脑端新的 DHCPACK 和 `iw dev ap0 station dump`，再用 `ssh opi hostname` 验证身份。

## VS Code 和 VNC

VS Code 安装 Remote - SSH 扩展，确认 `ssh opi hostname` 成功再运行 03。首次下载 VS Code Server 需要电脑或板子能获取安装包。

VNC 共享已有 X11 桌面。先让板子通过可上网的网络安装 x11vnc。已有本地安装可跳过 apt。以下命令在板端执行。

~~~bash
DISPLAY=:0 xdpyinfo | grep dimensions
sudo apt update
sudo apt install x11vnc
mkdir -p ~/.local/opt/opi-vnc
exit
~~~

在电脑 linux 文件夹执行。复制前备份已有的自定义 start.sh。

~~~bash
sudo apt install tigervnc-viewer
scp ../board/start.sh opi:.local/opt/opi-vnc/start.sh
bash 04-VNC.sh
~~~

首次按提示设置独立的 8 位 VNC 密码。看到 PORT=5905 后保留终端。若查看器没有自动打开，在 90 秒内另开终端运行 `xtigervncviewer 127.0.0.1::15905`。只通过本机回环 SSH 隧道连接。结束时关闭查看器和隧道。板子关机用 `sudo poweroff`，确认关机后再拔电。

## 常见问题

- **能看到热点但没有 IP**。核对 SSID、密码、天线和安全模式。板端查看 `journalctl -b -u NetworkManager -n 60`。no-secrets 单独出现无法证明密码错误。
- **能 ping 但 SSH 超时**。核对 `ip route get 板子地址`、手机热点隔离和板端 `systemctl status ssh`。
- **Permission denied**。区分电脑 sudo、板端登录和热点三种密码。确认公钥加到了正确用户。
- **VNC 黑屏或隧道失败**。确认板端 :0 有分辨率、用户拥有 X11 会话，电脑端 15905 没有被旧隧道占用。
