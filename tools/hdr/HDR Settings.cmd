@echo off
rem Opens the HDR settings window (HDR-Settings.ps1 in this folder).
start "" powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0HDR-Settings.ps1"
