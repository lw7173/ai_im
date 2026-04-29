@echo off
echo ========================================
echo 启动后端服务器
echo ========================================
echo.

cd /d %~dp0

echo 激活虚拟环境...
call venv\Scripts\activate.bat

echo.
echo 启动 FastAPI 服务器...
echo 访问地址: http://localhost:8000
echo API文档: http://localhost:8000/docs
echo.

python main.py

pause
