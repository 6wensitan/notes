@echo off
chcp 65001 >nul
cd /d "%~dp0"
for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format 'yyyy-MM-dd HH:mm'"') do set NOW=%%i
for /f "tokens=2" %%i in ('powershell -NoProfile -Command "Get-Date -Format 'yyyy-MM-dd HH:mm'"') do set NOW=%NOW% %%i

echo ===== 1/3 提交本地修改 =====
git add -A
git diff --cached --quiet
if errorlevel 1 (
  git commit -m "更新笔记 %NOW%"
) else (
  echo 本地没有新的修改。
)

echo.
echo ===== 2/3 拉取远程更新 =====
git pull --rebase --autostash
if errorlevel 1 (
  echo.
  echo [出错] 拉取失败，可能有冲突，请把上面的信息发给 Claude。
  pause
  exit /b 1
)

echo.
echo ===== 3/3 推送到 GitHub =====
git push
if errorlevel 1 (
  echo.
  echo [出错] 推送失败，请检查网络，或把上面的信息发给 Claude。
  pause
  exit /b 1
)

echo.
echo 同步完成！
pause
