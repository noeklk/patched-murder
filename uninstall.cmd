@echo off
rem Harpy Express - desinstalle le correctif mcmurder-tweaks.
title Harpy Express - desinstallation du correctif
powershell -NoProfile -ExecutionPolicy Bypass -Command "$env:MCMURDER_UNINSTALL='1'; irm https://raw.githubusercontent.com/noeklk/patched-murder/main/install.ps1 | iex"
echo.
pause
