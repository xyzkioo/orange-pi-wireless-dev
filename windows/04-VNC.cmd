@echo off
setlocal
echo Orange Pi - VNC over SSH
ssh.exe -t -o StrictHostKeyChecking=yes -o ConnectTimeout=8 opi "sh ~/.local/opt/opi-vnc/start.sh setup"
if errorlevel 1 goto fail
echo Keep this window open. Close Viewer to end the session.
powershell.exe -NoProfile -Command "& ssh.exe -T -o StrictHostKeyChecking=yes -o ExitOnForwardFailure=yes -o ConnectTimeout=8 -L 127.0.0.1:15905:127.0.0.1:5905 opi 'sh ~/.local/opt/opi-vnc/start.sh' | ForEach-Object { Write-Host $_; if ($_ -eq 'PORT=5905') {Start-Process -FilePath 'C:\Program Files\RealVNC\VNC Viewer\vncviewer.exe' -ArgumentList '127.0.0.1::15905'} }; exit $LASTEXITCODE"
if errorlevel 1 goto fail
exit /b 0
:fail
echo Check SSH and VNC password setup.
pause
