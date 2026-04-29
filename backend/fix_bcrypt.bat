@echo off
chcp 65001 >nul
echo ========================================
echo 修复bcrypt版本问题
echo ========================================
echo.

echo [1/3] 卸载当前bcrypt版本...
call venv\Scripts\activate
pip uninstall bcrypt -y

echo.
echo [2/3] 安装兼容版本的bcrypt...
pip install bcrypt==4.0.1

echo.
echo [3/3] 验证安装...
pip show bcrypt

echo.
echo ========================================
echo 修复完成！
echo ========================================
echo.
echo 现在可以重启后端服务：
echo   python main.py
echo.
pause
