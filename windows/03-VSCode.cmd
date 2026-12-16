@echo off
call code.cmd --new-window --folder-uri "vscode-remote://ssh-remote+opi/home/orangepi"
if errorlevel 1 pause
