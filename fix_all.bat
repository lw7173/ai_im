@echo off
chcp 65001 >nul
echo ========================================
echo 修复所有已知问题
echo ========================================
echo.
echo 本脚本将修复：
echo 1. bcrypt版本冲突
echo 2. 前端tslib依赖缺失
echo 3. Vite缓存问题
echo.
pause

echo.
echo ========================================
echo [1/2] 修复后端依赖
echo ========================================
cd backend
echo 激活虚拟环境...
call venv\Scripts\activate
echo 卸载不兼容的bcrypt...
pip uninstall bcrypt -y
echo 安装兼容版本的bcrypt...
pip install bcrypt==4.0.1
echo ✅ 后端依赖修复完成
cd ..

echo.
echo ========================================
echo [2/2] 修复前端依赖
echo ========================================
cd admin_frontend
echo 安装tslib...
call npm install tslib
echo 清理Vite缓存...
if exist "node_modules\.vite" (
    rmdir /s /q "node_modules\.vite"
    echo ✅ Vite缓存已清理
)
echo ✅ 前端依赖修复完成
cd ..

echo.
echo ========================================
echo 修复完成！
echo ========================================
echo.
echo 现在可以启动服务：
echo.
echo 后端（终端1）：
echo   cd backend
echo   python main.py
echo.
echo 前端（终端2）：
echo   cd admin_frontend
echo   npm run dev
echo.
echo 然后访问: http://localhost:5174
echo 管理员账号: admin / admin123
echo.
pause
