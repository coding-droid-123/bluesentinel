@echo off
setlocal
cd /d "%~dp0"

set "TAILSCALE="
for /f "delims=" %%I in ('where tailscale 2^>nul') do if not defined TAILSCALE set "TAILSCALE=%%I"
if not defined TAILSCALE if exist "%ProgramFiles%\Tailscale\tailscale.exe" set "TAILSCALE=%ProgramFiles%\Tailscale\tailscale.exe"
if not defined TAILSCALE (
    echo Tailscale is not installed or is not on PATH.
    echo Install and sign in to Tailscale on this computer first.
    exit /b 1
)

"%TAILSCALE%" status
if errorlevel 1 (
    echo Tailscale is not connected. Sign in to this device, then try again.
    exit /b 1
)

curl --fail --silent http://127.0.0.1:5173/ >nul
if errorlevel 1 (
    echo Frontend is not responding at http://127.0.0.1:5173.
    echo Start the frontend before enabling Tailscale access.
    exit /b 1
)

curl --fail --silent http://127.0.0.1:8000/docs >nul
if errorlevel 1 (
    echo Backend is not responding at http://127.0.0.1:8000.
    echo Start the backend before enabling Tailscale access.
    exit /b 1
)

echo.
echo Current Tailscale Serve configuration:
"%TAILSCALE%" serve status
echo.
choice /m "Continue? This configures this device's HTTPS ports 443 and 8443 for BlueSentinel"
if errorlevel 2 exit /b 0

"%TAILSCALE%" serve --bg --https=443 http://127.0.0.1:5173
if errorlevel 1 exit /b 1

"%TAILSCALE%" serve --bg --https=8443 http://127.0.0.1:8000
if errorlevel 1 (
    echo API forwarding failed. Review the Serve status and remove the frontend mapping if needed.
    "%TAILSCALE%" serve status
    exit /b 1
)

echo.
echo BlueSentinel is now available over your tailnet:
"%TAILSCALE%" serve status
