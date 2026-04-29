# 项目完整启动指南

## 📋 项目结构

```
QA2/
├── backend/              # 后端服务 (FastAPI)
│   ├── main.py          # 主程序
│   └── requirements.txt # Python 依赖
├── user_frontend/       # 用户前端 (React + Vite)
│   ├── package.json     # 项目配置
│   └── .env.development # 开发环境配置
└── admin_frontend/      # 管理后台 (React + Vite)
    ├── package.json     # 项目配置
    └── .env.development # 开发环境配置
```

## 🚀 快速启动（开发环境）

### 一键启动所有服务

#### Windows (PowerShell)

创建 `start_all.bat`:
```batch
@echo off
echo 启动所有服务...

start "Backend" cmd /k "cd backend && python main.py"
timeout /t 3
start "User Frontend" cmd /k "cd user_frontend && npm run dev"
timeout /t 2
start "Admin Frontend" cmd /k "cd admin_frontend && npm run dev"

echo 所有服务已启动！
```

双击运行 `start_all.bat`

#### 手动启动

**终端 1 - 后端**:
```bash
cd backend
python main.py
```

**终端 2 - 用户前端**:
```bash
cd user_frontend
npm run dev
```

**终端 3 - 管理后台**:
```bash
cd admin_frontend
npm run dev
```

## 📝 详细启动步骤

### 1️⃣ 启动后端服务

```bash
# 进入后端目录
cd backend

# 安装依赖（首次运行）
pip install -r requirements.txt

# 启动服务
python main.py
```

**启动成功标志**:
```
INFO:     Uvicorn running on http://0.0.0.0:8000
INFO:     Application startup complete.
```

**访问地址**:
- API 文档: http://localhost:8000/docs
- 健康检查: http://localhost:8000/

### 2️⃣ 启动用户前端

```bash
# 进入用户前端目录
cd user_frontend

# 安装依赖（首次运行）
npm install

# 启动开发服务器
npm run dev
```

**启动成功标志**:
```
➜  Local:   http://localhost:5173/
➜  Network: http://140.3.181.9:5173/
```

**访问地址**:
- 本机: http://localhost:5173/
- 局域网: http://你的IP:5173/

### 3️⃣ 启动管理后台

```bash
# 进入管理后台目录
cd admin_frontend

# 安装依赖（首次运行）
npm install

# 启动开发服务器
npm run dev
```

**启动成功标志**:
```
➜  Local:   http://localhost:5174/
➜  Network: http://140.3.181.9:5174/
```

**访问地址**:
- 本机: http://localhost:5174/
- 局域网: http://你的IP:5174/

## 🔧 环境配置

### 配置后端地址

#### 使用自动配置脚本（推荐）

```bash
# 双击运行
update_env.bat
```

按提示输入后端地址（如 `140.3.181.9` 或 `localhost`）

#### 手动配置

**user_frontend/.env.development**:
```env
VITE_API_BASE_URL=http://localhost:8000/api
VITE_WS_BASE_URL=ws://localhost:8000
```

**admin_frontend/.env.development**:
```env
VITE_API_BASE_URL=http://localhost:8000/api
VITE_API_HOST=http://localhost:8000
```

**注意**: 修改环境变量后需要重启前端服务！

## 🎯 服务端口说明

| 服务 | 端口 | 访问地址 | 说明 |
|------|------|----------|------|
| 后端 API | 8000 | http://localhost:8000 | FastAPI 服务 |
| 用户前端 | 5173 | http://localhost:5173 | React 应用 |
| 管理后台 | 5174 | http://localhost:5174 | React 应用 |

## 🔑 初始账号

### 创建管理员账号

```bash
cd backend
python create_admin.py
```

按提示输入管理员信息。

### 创建测试用户

```bash
cd backend
python create_test_users.py
```

## ✅ 启动检查清单

### 后端服务
- [ ] Python 已安装 (python --version)
- [ ] 依赖已安装 (pip install -r requirements.txt)
- [ ] 数据库文件存在 (qa_system.db)
- [ ] 服务已启动 (python main.py)
- [ ] API 文档可访问 (http://localhost:8000/docs)

### 用户前端
- [ ] Node.js 已安装 (node --version)
- [ ] 依赖已安装 (npm install)
- [ ] 环境变量已配置 (.env.development)
- [ ] 服务已启动 (npm run dev)
- [ ] 页面可访问 (http://localhost:5173)

### 管理后台
- [ ] Node.js 已安装 (node --version)
- [ ] 依赖已安装 (npm install)
- [ ] 环境变量已配置 (.env.development)
- [ ] 管理员账号已创建
- [ ] 服务已启动 (npm run dev)
- [ ] 页面可访问 (http://localhost:5174)

## 🐛 常见问题

### 1. 后端启动失败

**问题**: `ModuleNotFoundError: No module named 'xxx'`

**解决**:
```bash
pip install -r requirements.txt
```

### 2. 前端端口被占用

**问题**: `Port 5173 is in use`

**解决**:
```bash
# 查找并结束占用端口的进程
netstat -ano | findstr "5173"
taskkill /PID <进程ID> /F
```

### 3. API 请求失败

**问题**: 前端无法连接后端

**检查**:
- [ ] 后端服务是否启动
- [ ] 环境变量配置是否正确
- [ ] 后端 CORS 是否配置
- [ ] 防火墙是否阻止

### 4. WebSocket 连接失败

**问题**: 聊天功能无法使用

**检查**:
- [ ] 后端 WebSocket 服务是否启动
- [ ] `VITE_WS_BASE_URL` 配置是否正确
- [ ] 网络连接是否稳定

## 🔍 验证服务状态

### 检查后端

```bash
# 访问 API 文档
curl http://localhost:8000/docs

# 或在浏览器打开
http://localhost:8000/docs
```

### 检查前端

```bash
# 用户前端
curl http://localhost:5173

# 管理后台
curl http://localhost:5174
```

### 检查环境变量

在浏览器控制台（F12）运行：
```javascript
console.log('API:', import.meta.env.VITE_API_BASE_URL);
console.log('WS:', import.meta.env.VITE_WS_BASE_URL);
console.log('Host:', import.meta.env.VITE_API_HOST);
```

## 🏭 生产环境部署

### 1. 配置生产环境变量

**user_frontend/.env.production**:
```env
VITE_API_BASE_URL=https://api.yourdomain.com/api
VITE_WS_BASE_URL=wss://api.yourdomain.com
```

**admin_frontend/.env.production**:
```env
VITE_API_BASE_URL=https://api.yourdomain.com/api
VITE_API_HOST=https://api.yourdomain.com
```

### 2. 构建前端

```bash
# 用户前端
cd user_frontend
npm run build

# 管理后台
cd admin_frontend
npm run build
```

### 3. 部署

详见各项目的 `START_GUIDE.md` 文件。

## 📚 详细文档

- `backend/README.md` - 后端文档
- `user_frontend/START_GUIDE.md` - 用户前端启动指南
- `admin_frontend/START_GUIDE.md` - 管理后台启动指南
- `ENV_CONFIG_GUIDE.md` - 环境变量配置指南
- `QUICK_REFERENCE.md` - 快速参考

## 🎯 开发流程

1. **启动后端** → 等待启动完成
2. **启动用户前端** → 测试用户功能
3. **启动管理后台** → 测试管理功能
4. **开发调试** → 修改代码，热更新生效
5. **测试功能** → 确保所有功能正常

## 🔒 安全提示

### 开发环境
- ✅ 使用 HTTP/WS
- ✅ 可以使用 IP 地址
- ✅ 允许所有来源（CORS）
- ⚠️ 不要暴露到公网

### 生产环境
- ✅ 使用 HTTPS/WSS
- ✅ 使用域名
- ✅ 严格配置 CORS
- ✅ 启用防火墙
- ✅ 定期更新依赖
- ✅ 使用强密码

## 🎉 快速命令参考

```bash
# 后端
cd backend && python main.py

# 用户前端
cd user_frontend && npm run dev

# 管理后台
cd admin_frontend && npm run dev

# 创建管理员
cd backend && python create_admin.py

# 更新环境变量
update_env.bat

# 构建生产版本
cd user_frontend && npm run build
cd admin_frontend && npm run build
```

---

**祝你开发顺利！** 🚀

如有问题，请查看各项目的详细文档或联系技术支持。
