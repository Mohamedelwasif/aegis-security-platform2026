@echo off
setlocal
echo ==========================================
echo      AEGIS Security Platform - GitHub Sync
echo ==========================================
echo.
echo This script will help you push your code to GitHub.
echo.
echo Please create a NEW repository at https://github.com/new
echo (Do not initialize it with a README, .gitignore, or License)
echo.
set /p REPO_URL="Paste your new Repository URL here (e.g., https://github.com/username/repo.git): "

if "%REPO_URL%"=="" goto error

echo.
echo Setting remote to: %REPO_URL%
git remote remove origin 2>nul
git remote add origin %REPO_URL%

echo.
echo Pushing code to main branch...
git branch -M main
git push -u origin main

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo [ERROR] Push failed. 
    echo Possible reasons:
    echo  1. The repository URL is incorrect.
    echo  2. You are not logged in (a browser window might have opened for login).
    echo  3. The repository is not empty (contains a README or other files).
    echo.
    pause
    exit /b 1
)

echo.
echo [SUCCESS] Code pushed successfully!
pause
exit /b 0

:error
echo.
echo [ERROR] No URL provided. Exiting.
pause
exit /b 1
