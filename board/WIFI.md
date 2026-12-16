# 无屏配置手机热点

适用厂商 Orange Pi 5 Pro Ubuntu Jammy XFCE、NetworkManager。不同发行版先检查镜像文档。所有操作都在自己的板子和读卡器上完成。

## 从未开机的卡

1. 烧录正确的 5 Pro 镜像。Windows 提示格式化时取消。在 Linux 电脑或 USB 直通的 Ubuntu 虚拟机中插入读卡器。
2. 用 lsblk -o NAME,TRAN,SIZE,FSTYPE,MOUNTPOINTS 确认读卡器和卡内 ext4 根分区。打开挂载的卡，检查 etc/orangepi-release 中 BOARD=orangepi5pro。以下所有路径均相对于卡的根目录，千万别改电脑本身的 /boot。
3. 找到 boot/orangepi_first_run.txt.template，复制为同目录的 orangepi_first_run.txt。用本地管理员权限编辑副本，替换已有同名行，保留其余模板。建议首次使用简单英文热点名。含单引号的值不能直接套入此格式。

~~~text
FR_general_delete_this_file_after_completion=1
FR_net_change_defaults=1
FR_net_ethernet_enabled=0
FR_net_wifi_enabled=1
FR_net_wifi_ssid='YOUR_WIFI_NAME'
FR_net_wifi_key='YOUR_WIFI_PASSWORD'
FR_net_wifi_countrycode='CN'
FR_net_use_static=0
~~~

国家代码换成设备所在地。配置含明文密码，设置 root 所有、权限 600，不要上传。安全卸载后把卡插到断电的板子里。打开热点后再通电，首次启动留几分钟。没有模板就不要照抄其他系统的文件。

## 已开过机的卡

不要重跑首次初始化。已有 SSH 时最简单，在板子上运行以下命令，按提示输入密码。切换 Wi-Fi 会断开当前 SSH，请先准备好新的热点。

~~~bash
sudo nmcli --ask device wifi connect '新的热点名'
~~~

若完全无法登录，在板子正常关机、断电后，把 SD 卡接到 Linux 电脑。核对卡内 etc/netplan/orangepi-default.yaml 使用 NetworkManager，再用管理员权限在卡内 etc/NetworkManager/system-connections 下新建 phone.nmconnection。不要覆盖其他配置。下面以 WPA2 个人版为例，SSID 可用 UTF-8 中文，密码在本机填，不要提交文件。

~~~ini
[connection]
id=phone
type=wifi
autoconnect=true
autoconnect-priority=100
autoconnect-retries=0

[wifi]
mode=infrastructure
ssid=YOUR_WIFI_NAME

[wifi-security]
key-mgmt=wpa-psk
psk=YOUR_WIFI_PASSWORD

[ipv4]
method=auto

[ipv6]
method=auto
~~~

务必设置文件所有者 root:root、权限 600。安全卸载后再把卡装回，打开热点并启动板子。返回 [使用说明](../README.md)。

## 同时保存电脑热点与手机热点

已有一种方式能登录板子时，按 [Linux 手册的双热点配置](../linux/README.md#双热点配置) 添加第二个网络，无需再拔卡。板端命令也可在 Windows 的 SSH 终端执行。
