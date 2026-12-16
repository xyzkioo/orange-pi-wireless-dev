@echo off
setlocal
ssh.exe -o ConnectTimeout=6 -o StrictHostKeyChecking=yes opi "hostname && ip -4 -br addr show dev wlan0 && ip -6 -br addr show dev wlan0 scope link"
if errorlevel 1 echo Check SSH alias, hotspot isolation and Wi-Fi interface number.
echo Use the first wlan0 IPv4 without the slash suffix.
pause
