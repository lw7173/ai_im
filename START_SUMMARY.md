# 启动指南总结

## 🎯 快速开始

### 最简单的方式：一键启动

```bash
# 双击运行
start_all.bat
```

这将自动启动：
1. 后端服务 (端口 8000)
2. 用户前端 (端口 5173)
3. 管理后台 (端口 5174)

## 📋 访问地址

| 服务 | 开发环境 | 生产环境 |
|------|----------|----------|
| 后端 API | http://localhost:8000 | https://api.yourdomain.com |
| 用户前端 | http://localhost:5173 | https://yourdomain.com |
| 管理后台 | http://localhost:5174 | https://admin.yourdomain.com |

## 🚀 手动启动

### user_frontend (用户前端)

```bash
cd user_frontend
npm install        # 首次运行
npm run dev        # 开发环境
npm run build      # 生产构建
npm run preview    # 预览生产版本
```

**端口**: 5173  
**详细文档**: `user_frontend/START_GUIDE.md`

### admin_frontend (管理后台)

```bash
cd admin_frontend
npm install        # 首次运行
npm run dev        # 开发环境
npm run build      # 生产构建
npm run preview    # 预览生产版本
```

**端口**: 5174  
**详细文档**: `admin_frontend/START_GUIDE.md`

### backend (后端服务)

```bash
cd backend
pip install -r requirements.txt  # 首次运行
python main.py                    # 启动服务
```

**端口**: 8000  
**API 文档**: http://localhost:8000/docs

## 🔧 环境配置

### 快速配置（推荐）

```bash
# 双击运行配置脚本
update_env.bat
```

### 手动配置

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

**重要**: 修改后需要重启服务！

## 📚 完整文档

| 文档 | 说明 |
|------|------|
| `PROJECT_START_GUIDE.md` | 项目完整启动指南 |
| `user_frontend/START_GUIDE.md` | 用户前端详细指南 |
| `admin_frontend/START_GUIDE.md` | 管理后台详细指南 |
| `ENV_CONFIG_GUIDE.md` | 环境变量配置指南 |
| `QUICK_REFERENCE.md` | 快速参考卡片 |

## 🔑 初始账号

### 创建管理员

```bash
cd backend
python create_admin.py
```

### 创建测试用户

```bash
cd backend
python create_test_users.py
```

## ✅ 启动检查

- [ ] 后端服务已启动 (http://localhost:8000/docs)
- [ ] 用户前端已启动 (http://localhost:5173)
- [ ] 管理后台已启动 (http://localhost:5174)
- [ ] 环境变量已配置
- [ ] 管理员账号已创建

## 🐛 常见问题

### 端口被占用

```bash
# 查找占用端口的进程
netstat -ano | findstr "端口号"

# 结束进程
taskkill /PID <进程ID> /F
```

### 依赖安装失败

```bash
# 清除缓存
npm cache clean --force

# 重新安装
npm install
```

### API 请求失败

- 检查后端是否启动
- 检查环境变量配置
- 检查网络连接

## 🎉 就这么简单！

1. 运行 `start_all.bat` 启动所有服务
2. 访问 http://localhost:5173 使用用户端
3. 访问 http://localhost:5174 使用管理端

---

**开发愉快！** 🚀
