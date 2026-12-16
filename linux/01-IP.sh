#!/bin/bash
set -eu
if [[ ${1:-} == local ]]; then
    # Read the local hotspot leases before SSH is configured.
    shopt -s nullglob
    leases=(/tmp/create_ap.*.conf.*/dnsmasq.leases)
    (("${#leases[@]}")) || { echo '未找到 create_ap 租约，请检查热点。' >&2; exit 1; }
    awk -v now="$(date +%s)" '$1==0 || $1>now {print $3,$4,$2; seen=1} END {if(!seen) print "暂无有效租约"}' "${leases[@]}"
    exit
fi
exec ssh -o StrictHostKeyChecking=yes opi 'ip -br -4 addr show dev wlan0'
