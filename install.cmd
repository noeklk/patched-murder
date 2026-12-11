@echo off
rem Harpy Express - installe le correctif mcmurder-tweaks dans le profil Modrinth App.
rem Double-cliquez sur ce fichier (Minecraft doit etre ferme).
title Harpy Express - correctif mcmurder-tweaks
powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://raw.githubusercontent.com/noeklk/patched-murder/main/install.ps1 | iex"
echo.
pause
