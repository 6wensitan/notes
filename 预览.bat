@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo 正在启动本地预览，浏览器打开 http://localhost:3000 （关闭此窗口即停止）
where npx >nul 2>nul && (
  start "" http://localhost:3000
  npx docsify-cli serve . --port 3000
  goto :eof
)
where python >nul 2>nul && (
  start "" http://localhost:3000
  python -m http.server 3000
  goto :eof
)
echo [提示] 没找到 Node.js 或 Python，请先安装其中一个（推荐 Node.js：nodejs.org）。
pause
