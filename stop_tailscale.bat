@echo off
setlocal

set "TAILSCALE="
for /f "delims=" %%I in ('where tailscale 2^>nul') do if not defined TAILSCALE set "TAILSCALE=%%I"
if not defined TAILSCALE if exist "%ProgramFiles%\Tailscale\tailscale.exe" set "TAILSCALE=%ProgramFiles%\Tailscale\tailscale.exe"
if not defined TAILSCALE (
    echo Tailscale is not installed or is not on PATH.
    exit /b 1
)

echo Current Tailscale Serve configuration:
"%TAILSCALE%" serve status
echo.
echo Warning: turning off ports 443 and 8443 can also remove other apps' Serve routes on those ports.
choice /m "Continue and disable all Tailscale Serve routes on ports 443 and 8443"
if errorlevel 2 exit /b 0

"%TAILSCALE%" serve --https=443 off
if errorlevel 1 exit /b 1

"%TAILSCALE%" serve --https=8443 off
if errorlevel 1 exit /b 1

echo BlueSentinel Tailscale Serve mappings removed.
