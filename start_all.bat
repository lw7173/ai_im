@echo off
chcp 65001 >nul
echo ========================================
echo 启动所有服务
echo ========================================
echo.

echo [1/3] 启动后端服务...
start "Backend Server" cmd /k "cd backend && echo 正在启动后端服务... && python main.py"

echo 等待后端启动...
timeout /t 5 /nobreak >nul

echo.
echo [2/3] 启动用户前端...
start "User Frontend" cmd /k "cd user_frontend && echo 正在启动用户前端... && npm run dev"

echo 等待用户前端启动...
timeout /t 3 /nobreak >nul

echo.
echo [3/3] 启动管理后台...
start "Admin Frontend" cmd /k "cd admin_frontend && echo 正在启动管理后台... && npm run dev"

echo.
echo ========================================
echo 所有服务已启动！
echo ========================================
echo.
echo 访问地址:
echo   - 后端 API:  http://localhost:8000/docs
echo   - 用户前端:  http://localhost:5173/
echo   - 管理后台:  http://localhost:5174/
echo.
echo 提示:
echo   - 关闭窗口将停止对应的服务
echo   - 按 Ctrl+C 可以停止服务
echo.

pause
