@echo off
chcp 65001 >nul
echo ========================================
echo 启动测试环境
echo ========================================
echo.

echo [1/2] 启动后端服务...
start "后端服务" cmd /k "cd backend && python main.py"
timeout /t 3 >nul

echo [2/2] 启动前端服务...
start "前端服务" cmd /k "cd admin_frontend && npm run dev"

echo.
echo ========================================
echo 服务启动完成！
echo ========================================
echo.
echo 后端地址: http://localhost:8000
echo 前端地址: http://localhost:5174
echo.
echo 管理员账号:
echo   用户名: admin
echo   密码: admin123
echo.
echo 请等待服务完全启动后再访问前端页面
echo ========================================
pause
