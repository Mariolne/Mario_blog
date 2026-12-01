@echo off
setlocal
cd /d "%~dp0"

echo ========================================
echo   Mario Blog - Publish
echo ========================================
echo.

echo [1/3] Clean AI marks...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0clean-mark.ps1" >nul 2>&1

echo [2/3] Build site...
hugo --gc --minify >nul 2>&1
if errorlevel 1 (
    echo.
    echo BUILD FAILED - see error above
    echo Content was NOT pushed.
    goto end
)
echo Build OK.

echo [3/3] Commit and push...
git add -A >nul 2>&1
git diff --cached --quiet 2>nul
if errorlevel 1 (
    git commit -m "publish" >nul 2>&1
    echo Committed.
) else (
    echo Nothing to commit.
)

git push >nul 2>&1
if not errorlevel 1 goto pushed

echo Push failed, retrying with DNS flush...
ipconfig /flushdns >nul 2>&1
ping -n 3 127.0.0.1 >nul 2>&1
git push >nul 2>&1
if not errorlevel 1 goto pushed

echo.
echo PUSH FAILED - check network or GitHub login.
echo Content is committed locally, safe to retry later.
goto end

:pushed
echo.
echo ========================================
echo   PUBLISHED
echo   https://mariolne.github.io/Mario_blog/
echo   Updates in ~1 min
echo ========================================
goto end

:end
echo.
pause