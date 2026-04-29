@echo off
chcp 65001 >nul
echo ========================================
echo 修复前端依赖问题
echo ========================================
echo.

cd admin_frontend

echo [1/4] 清理Vite缓存...
if exist "node_modules\.vite" (
    rmdir /s /q "node_modules\.vite"
    echo ✅ Vite缓存已清理
) else (
    echo ⚠️  Vite缓存不存在，跳过
)

echo.
echo [2/4] 检查tslib是否安装...
call npm list tslib >nul 2>&1
if %errorlevel% neq 0 (
    echo ⚠️  tslib未安装，正在安装...
    call npm install tslib
    echo ✅ tslib安装完成
) else (
    echo ✅ tslib已安装
)

echo.
echo [3/4] 检查echarts依赖...
call npm list echarts echarts-for-react >nul 2>&1
if %errorlevel% neq 0 (
    echo ⚠️  echarts依赖缺失，正在安装...
    call npm install echarts echarts-for-react
    echo ✅ echarts依赖安装完成
) else (
    echo ✅ echarts依赖已安装
)

echo.
echo [4/4] 验证依赖...
call npm list echarts echarts-for-react tslib
echo.

echo ========================================
echo 修复完成！
echo ========================================
echo.
echo 现在可以启动前端服务：
echo   cd admin_frontend
echo   npm run dev
echo.
pause
