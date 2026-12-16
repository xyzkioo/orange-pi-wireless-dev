#!/bin/bash
cd -- "$(dirname -- "$(realpath -- "${BASH_SOURCE[0]}")")/.." || exit 1
run_hotspot() {
    if [[ -L .local-hotspot && -f .local-hotspot/opi-hotspot.sh ]]; then
        case $1 in
          start) bash .local-hotspot/opi-hotspot.sh ;;
          stop) bash .local-hotspot/opi-stop.sh ;;
          status) bash .local-hotspot/opi-hotspot.sh status ;;
        esac
    elif [[ $1 == start ]]; then
        mapfile -t nics < <(nmcli -t -f DEVICE,TYPE device status | awk -F: '$2=="wifi" && $1!="ap0" {print $1}')
        if (( ${#nics[@]} == 1 )); then nic=${nics[0]}; else
            nmcli device status
            read -rp '请选择电脑无线接口名：' nic
        fi
        bash hotspot.sh start "$nic"
    else
        bash hotspot.sh "$1"
    fi
}
case "$1" in
  01-*) bash 01-IP.sh local || true
        if ip link show ap0 >/dev/null 2>&1; then ip neigh show dev ap0; else bash 01-IP.sh; fi ;;
  02-*) bash 02-SSH.sh ;;
  03-*) bash 03-VSCode.sh ;;
  04-*) bash 04-VNC.sh ;;
  05-*) run_hotspot start ;;
  06-*) run_hotspot stop ;;
  07-*) run_hotspot status ;;
  *) echo '无法识别入口，请保留文件名前的编号。'; false ;;
esac
rc=$?
if ((rc != 0 && rc != 130)); then echo "操作未完成（$rc），请查看上方提示和 README.md。"; fi
read -rp '按回车关闭窗口。'
exit "$rc"
