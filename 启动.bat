@echo off
setlocal EnableExtensions DisableDelayedExpansion
chcp 65001 >nul
title Bujo Desktop
pushd "%~dp0" || goto badPath
if not exist "package.json" goto wrongFolder
where node.exe >nul 2>&1 || goto noNode
where npm.cmd >nul 2>&1 || goto noNode
node -e "const p=require('./package.json'); process.exit(p.scripts?.start && (p.devDependencies?.electron || p.dependencies?.electron) ? 0 : 1)"
if errorlevel 1 goto wrongFolder

if not exist "node_modules\.bin\electron.cmd" goto install
if exist "node_modules\electron\dist\electron.exe" goto launch
:install
echo 正在安装项目依赖，首次下载 Electron 可能需要几分钟……
call npm.cmd install --include=dev
if errorlevel 1 goto installFailed
if not exist "node_modules\electron\dist\electron.exe" goto installFailed
if not exist "node_modules\.bin\electron.cmd" goto installFailed

:launch
echo 正在启动子弹笔记，请保持本窗口打开……
call npm.cmd start
if errorlevel 1 goto launchFailed
popd
exit /b 0

:wrongFolder
echo 未识别到 Electron 项目。请把启动脚本放在 bujo-desktop 的 package.json 旁边。
goto failed
:noNode
echo 找不到 Node.js 或 npm。请从 https://nodejs.org/ 安装 Node.js LTS 后重新双击。
goto failed
:installFailed
echo 依赖安装未完成，请检查网络和上方报错。若 Electron 下载中断，可在项目目录运行 npm rebuild electron 后重试。
goto failed
:launchFailed
echo 启动失败，请查看上方报错。更新项目后若缺少依赖，请在项目目录运行 npm install 再重试。
:failed
popd
pause
exit /b 1
:badPath
echo 无法进入脚本所在目录，请检查路径和访问权限。
pause
exit /b 1
