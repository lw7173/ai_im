@echo off
chcp 65001 >nul
echo ========================================
echo 环境变量配置工具
echo ========================================
echo.

:input_ip
set /p SERVER_IP="请输入后端服务器的 IP 地址或域名 (默认: localhost): "
if "%SERVER_IP%"=="" set SERVER_IP=localhost

set /p SERVER_PORT="请输入后端服务器的端口 (默认: 8000): "
if "%SERVER_PORT%"=="" set SERVER_PORT=8000

echo.
echo ========================================
echo 配置信息确认
echo ========================================
echo 后端地址: %SERVER_IP%:%SERVER_PORT%
echo.
echo 将配置以下地址:
echo   - HTTP API: http://%SERVER_IP%:%SERVER_PORT%/api
echo   - WebSocket: ws://%SERVER_IP%:%SERVER_PORT%
echo.

set /p CONFIRM="确认配置? (Y/N): "
if /i not "%CONFIRM%"=="Y" goto input_ip

echo.
echo 正在配置 user_frontend...

(
echo # 开发环境配置
echo.
echo # 后端 API 基础地址
echo VITE_API_BASE_URL=http://%SERVER_IP%:%SERVER_PORT%/api
echo.
echo # WebSocket 基础地址
echo VITE_WS_BASE_URL=ws://%SERVER_IP%:%SERVER_PORT%
echo.
echo # 配置时间: %date% %time%
) > user_frontend\.env.development

echo [OK] user_frontend/.env.development 已更新

echo.
echo 正在配置 admin_frontend...

(
echo # 开发环境配置
echo.
echo # 后端 API 基础地址
echo VITE_API_BASE_URL=http://%SERVER_IP%:%SERVER_PORT%/api
echo.
echo # 后端主机地址（用于流式请求等特殊场景）
echo VITE_API_HOST=http://%SERVER_IP%:%SERVER_PORT%
echo.
echo # 配置时间: %date% %time%
) > admin_frontend\.env.development

echo [OK] admin_frontend/.env.development 已更新

echo.
echo ========================================
echo 配置完成！
echo ========================================
echo.
echo 后端地址: http://%SERVER_IP%:%SERVER_PORT%
echo.
echo 访问地址:
echo   - 用户前端: http://localhost:5173/ 或 http://你的IP:5173/
echo   - 管理后台: http://localhost:5174/ 或 http://你的IP:5174/
echo.
echo 重要提示:
echo   1. 请重启前端开发服务器 (Ctrl+C 然后 npm run dev)
echo   2. 清除浏览器缓存 (Ctrl+Shift+Delete)
echo   3. 确保后端服务器正在运行
echo   4. 确保后端 CORS 配置允许前端地址
echo.

pause
