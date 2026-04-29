# 环境变量配置指南

## 📋 概述

所有前端项目的后端请求地址都已配置到 `.env` 文件中，方便迁移和部署。

## 📁 配置文件位置

### user_frontend (用户前端)
```
user_frontend/
├── .env.development    # 开发环境配置
└── .env.production     # 生产环境配置
```

### admin_frontend (管理后台)
```
admin_frontend/
├── .env.development    # 开发环境配置
└── .env.production     # 生产环境配置
```

## 🔧 环境变量说明

### user_frontend 环境变量

| 变量名 | 说明 | 默认值 | 示例 |
|--------|------|--------|------|
| `VITE_API_BASE_URL` | 后端 API 基础地址 | `http://localhost:8000/api` | `http://140.3.181.9:8000/api` |
| `VITE_WS_BASE_URL` | WebSocket 基础地址 | `ws://localhost:8000` | `ws://140.3.181.9:8000` |

**使用位置**:
- `src/services/api.js` - HTTP 请求
- `src/pages/Dashboard.jsx` - WebSocket 连接

### admin_frontend 环境变量

| 变量名 | 说明 | 默认值 | 示例 |
|--------|------|--------|------|
| `VITE_API_BASE_URL` | 后端 API 基础地址 | `http://localhost:8000/api` | `http://140.3.181.9:8000/api` |
| `VITE_API_HOST` | 后端主机地址（用于流式请求） | `http://localhost:8000` | `http://140.3.181.9:8000` |

**使用位置**:
- `src/services/api.js` - HTTP 请求
- `src/pages/AdminDashboard_new.jsx` - 流式请求（AI 生成工具、敏感词分析）

## 🚀 快速配置

### 场景 1: 本地开发（默认）

**无需修改**，直接使用默认配置：

```env
# user_frontend/.env.development
VITE_API_BASE_URL=http://localhost:8000/api
VITE_WS_BASE_URL=ws://localhost:8000

# admin_frontend/.env.development
VITE_API_BASE_URL=http://localhost:8000/api
VITE_API_HOST=http://localhost:8000
```

### 场景 2: 通过 IP 访问（局域网）

修改两个项目的 `.env.development` 文件：

```env
# user_frontend/.env.development
VITE_API_BASE_URL=http://140.3.181.9:8000/api
VITE_WS_BASE_URL=ws://140.3.181.9:8000

# admin_frontend/.env.development
VITE_API_BASE_URL=http://140.3.181.9:8000/api
VITE_API_HOST=http://140.3.181.9:8000
```

**注意**: 将 `140.3.181.9` 替换为你的实际 IP 地址！

### 场景 3: 生产环境部署

修改两个项目的 `.env.production` 文件：

```env
# user_frontend/.env.production
VITE_API_BASE_URL=https://api.yourdomain.com/api
VITE_WS_BASE_URL=wss://api.yourdomain.com

# admin_frontend/.env.production
VITE_API_BASE_URL=https://api.yourdomain.com/api
VITE_API_HOST=https://api.yourdomain.com
```

## 📝 配置步骤

### 1. 修改环境变量文件

根据你的部署环境，编辑对应的 `.env` 文件。

### 2. 重启开发服务器

**重要**: 修改 `.env` 文件后必须重启开发服务器！

```bash
# 停止服务器 (Ctrl+C)
# 然后重新启动

# user_frontend
cd user_frontend
npm run dev

# admin_frontend
cd admin_frontend
npm run dev
```

### 3. 清除浏览器缓存

```
Ctrl + Shift + Delete (清除缓存)
或
Ctrl + F5 (强制刷新)
```

## 🔍 验证配置

### 检查环境变量是否生效

在浏览器控制台（F12）中运行：

```javascript
// 检查 API 地址
console.log('API Base URL:', import.meta.env.VITE_API_BASE_URL);

// 检查 WebSocket 地址（仅 user_frontend）
console.log('WS Base URL:', import.meta.env.VITE_WS_BASE_URL);

// 检查 API Host（仅 admin_frontend）
console.log('API Host:', import.meta.env.VITE_API_HOST);
```

### 检查网络请求

1. 打开浏览器开发者工具（F12）
2. 切换到 "Network" 标签
3. 刷新页面
4. 查看请求的 URL 是否使用了正确的地址

## 📦 迁移步骤

### 迁移到新服务器

1. **获取新服务器的 IP 或域名**
   ```bash
   # 在新服务器上运行
   ipconfig  # Windows
   ifconfig  # Linux/Mac
   ```

2. **修改环境变量**
   
   编辑 `user_frontend/.env.development`:
   ```env
   VITE_API_BASE_URL=http://新服务器IP:8000/api
   VITE_WS_BASE_URL=ws://新服务器IP:8000
   ```
   
   编辑 `admin_frontend/.env.development`:
   ```env
   VITE_API_BASE_URL=http://新服务器IP:8000/api
   VITE_API_HOST=http://新服务器IP:8000
   ```

3. **重启前端服务**
   ```bash
   # 停止当前服务 (Ctrl+C)
   # 重新启动
   npm run dev
   ```

4. **测试功能**
   - 登录功能
   - API 请求
   - WebSocket 连接（用户端）
   - 流式请求（管理端）

## 🛠️ 代码中的使用方式

### HTTP 请求（axios）

```javascript
// src/services/api.js
import axios from 'axios';

const api = axios.create({
  baseURL: import.meta.env.VITE_API_BASE_URL || 'http://localhost:8000/api',
});

export default api;
```

### WebSocket 连接

```javascript
// src/pages/Dashboard.jsx
const wsBaseUrl = import.meta.env.VITE_WS_BASE_URL || 'ws://localhost:8000';
const ws = new WebSocket(`${wsBaseUrl}/ws/chat/${roomId}/${userId}`);
```

### Fetch 请求（流式）

```javascript
// src/pages/AdminDashboard_new.jsx
const apiHost = import.meta.env.VITE_API_HOST || 'http://localhost:8000';
const response = await fetch(`${apiHost}/api/admin/generate-tool?${params}`);
```

## ⚠️ 注意事项

### 1. 环境变量命名规则

- **必须以 `VITE_` 开头**才能在客户端代码中访问
- 不要在环境变量中存储敏感信息（如密钥、密码）

### 2. 修改后必须重启

- 修改 `.env` 文件后，必须重启开发服务器
- 热更新不会自动加载环境变量的变化

### 3. 生产环境构建

```bash
# 使用生产环境配置构建
npm run build

# 构建时会自动使用 .env.production 文件
```

### 4. 后端 CORS 配置

确保后端允许前端的访问地址：

```python
# backend/main.py
app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://localhost:5173",      # user_frontend 本地
        "http://localhost:5174",      # admin_frontend 本地
        "http://140.3.181.9:5173",    # user_frontend IP
        "http://140.3.181.9:5174",    # admin_frontend IP
    ],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
```

## 🔐 安全建议

### 开发环境
- ✅ 使用 HTTP 和 WS
- ✅ 可以使用 IP 地址
- ✅ 允许所有来源（CORS）

### 生产环境
- ✅ 使用 HTTPS 和 WSS
- ✅ 使用域名而非 IP
- ✅ 严格配置 CORS
- ✅ 启用防火墙和安全组
- ✅ 使用环境变量管理配置

## 📚 相关文档

- `IP_ACCESS_QUICK_START.md` - IP 访问快速指南
- `user_frontend/IP_ACCESS_GUIDE.md` - 用户前端访问指南
- `NETWORK_TROUBLESHOOTING.md` - 网络问题排查

## ✅ 配置完成检查清单

- [ ] 已创建 `.env.development` 文件
- [ ] 已创建 `.env.production` 文件
- [ ] 已修改环境变量为正确的地址
- [ ] 已重启开发服务器
- [ ] 已清除浏览器缓存
- [ ] 已测试 API 请求
- [ ] 已测试 WebSocket 连接（用户端）
- [ ] 已测试流式请求（管理端）
- [ ] 后端 CORS 已配置

## 🎉 完成！

现在你的前端项目已经完全使用环境变量配置，可以轻松迁移到任何环境！

只需修改 `.env` 文件中的地址，重启服务即可。
