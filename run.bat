@echo off
REM GitHub Branch Protection PowerShell Script Runner for Windows
REM This script provides easy ways to run the PowerShell branch protection test

setlocal enabledelayedexpansion

REM Check if PowerShell is available
powershell -Command "Write-Host 'PowerShell Available'" >nul 2>&1
if %errorlevel% neq 0 (
    echo Error: PowerShell is not available
    exit /b 1
)

REM Function to show usage
:show_usage
echo GitHub Branch Protection PowerShell Script Runner
echo.
echo Usage: %~nx0 [command] [options]
echo.
echo Commands:
echo   test                Test GitHub API connection and permissions (PowerShell)
echo   help                Show this help message
echo.
echo Options for test command:
echo   --token TOKEN       GitHub API token
echo   --org ORG           GitHub organization name (defaults to 'org')
echo   --team TEAM         Required team for approvals
echo   --verbose           Enable verbose output
echo.
echo Examples:
echo   %~nx0 test --token ghp_token --team deployment-team
echo   %~nx0 test --token ghp_token --org myorg --team reviewers --verbose
echo.
echo Environment Variables:
echo   GITHUB_TOKEN        GitHub API token
echo.
echo Note: This script now uses PowerShell instead of Python.
echo For the full branch protection functionality, use the original Python scripts.
goto :eof

REM Main script logic
set command=%1
if "%command%"=="" goto show_usage

if "%command%"=="test" (
    echo Testing GitHub API connection using PowerShell...
    powershell -ExecutionPolicy Bypass -File "Test-GitHubConnection.ps1" %2 %3 %4 %5 %6 %7 %8 %9
    goto :eof
)

if "%command%"=="help" goto show_usage
if "%command%"=="--help" goto show_usage
if "%command%"=="-h" goto show_usage

echo Unknown command: %command%
echo.
goto show_usage
