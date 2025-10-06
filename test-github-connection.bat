@echo off
REM GitHub Connection Test - PowerShell Script Launcher
REM This batch file makes it easy to run the PowerShell connection test script

setlocal enabledelayedexpansion

REM Set default values
set "DEFAULT_ORG=org"
set "SCRIPT_NAME=Test-GitHubConnection.ps1"

REM Check if PowerShell script exists
if not exist "%SCRIPT_NAME%" (
    echo Error: %SCRIPT_NAME% not found in current directory
    echo Please ensure you're running this from the correct directory
    pause
    exit /b 1
)

echo GitHub Branch Protection - Connection Test Launcher
echo =====================================================
echo.

REM Check for help request
if "%1"=="help" goto show_help
if "%1"=="--help" goto show_help
if "%1"=="-h" goto show_help
if "%1"=="/?" goto show_help

REM Get GitHub token
set "GITHUB_TOKEN_PARAM="
if defined GITHUB_TOKEN (
    echo Using GitHub token from environment variable
    set "GITHUB_TOKEN_PARAM=-GitHubToken '%GITHUB_TOKEN%'"
) else (
    set /p "USER_TOKEN=Enter your GitHub token (or press Enter to skip): "
    if not "!USER_TOKEN!"=="" (
        set "GITHUB_TOKEN_PARAM=-GitHubToken '!USER_TOKEN!'"
    )
)

REM Get team name
set /p "TEAM_NAME=Enter team name (required): "
if "%TEAM_NAME%"=="" (
    echo Error: Team name is required
    pause
    exit /b 1
)

REM Get organization (with default)
set /p "ORG_NAME=Enter organization name (default: %DEFAULT_ORG%): "
if "%ORG_NAME%"=="" set "ORG_NAME=%DEFAULT_ORG%"

REM Ask for verbose output
set /p "VERBOSE_CHOICE=Enable verbose output? (y/N): "
set "VERBOSE_PARAM="
if /i "%VERBOSE_CHOICE%"=="y" set "VERBOSE_PARAM=-VerboseOutput"

echo.
echo Running connection test with the following settings:
echo   Organization: %ORG_NAME%
echo   Team: %TEAM_NAME%
echo   Verbose: %VERBOSE_CHOICE%
echo.

REM Construct and run PowerShell command
set "PS_COMMAND=powershell -ExecutionPolicy Bypass -File "%SCRIPT_NAME%" -Organization '%ORG_NAME%' -TeamName '%TEAM_NAME%' %GITHUB_TOKEN_PARAM% %VERBOSE_PARAM%"

echo Executing: %PS_COMMAND%
echo.

%PS_COMMAND%

set "EXIT_CODE=%ERRORLEVEL%"

echo.
if %EXIT_CODE% equ 0 (
    echo Test completed successfully!
) else (
    echo Test completed with errors. Please review the output above.
)

pause
exit /b %EXIT_CODE%

:show_help
echo.
echo GitHub Connection Test - Batch File Launcher
echo.
echo This batch file helps you run the PowerShell connection test script easily.
echo.
echo Usage:
echo   %~nx0                 - Interactive mode (prompts for all parameters)
echo   %~nx0 help            - Show this help message
echo.
echo Environment Variables:
echo   GITHUB_TOKEN          - Your GitHub Personal Access Token
echo.
echo The script will prompt you for:
echo   - GitHub token (if not set in environment)
echo   - Team name (required)
echo   - Organization name (defaults to "%DEFAULT_ORG%")
echo   - Verbose output option
echo.
echo Examples:
echo   1. Set environment variable and run:
echo      set GITHUB_TOKEN=ghp_your_token_here
echo      %~nx0
echo.
echo   2. Run interactively (will prompt for token):
echo      %~nx0
echo.
echo For more detailed information, see PowerShell-Usage-Examples.md
echo.
pause
exit /b 0
