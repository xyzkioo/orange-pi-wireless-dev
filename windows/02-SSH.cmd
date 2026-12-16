@echo off
ssh.exe -o StrictHostKeyChecking=yes opi
if errorlevel 1 pause
