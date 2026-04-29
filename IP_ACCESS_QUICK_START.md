# 通过 IP 访问 - 快速开始

## ✅ 已完成的配置

1. ✅ Vite 配置 - 监听所有网络接口
2. ✅ 环境变量配置 - 支持动态配置 API 和 WebSocket 地址
3. ✅ API 配置 - 使用环境变量
4. ✅ WebSocket 配置 - 使用环境变量

## 🚀 三步快速配置

### 第 1 步: 获取你的 IP 地址

**Windows**:
```bash
ipconfig
```

**Linux/Mac**:
```bash
ifconfig
```

找到你的 IPv4 地址，例如: `192.168.1.100`

### 第 2 步: 修改环境变量

编辑 `user_frontend/.env.development` 文件:

```env
# 将下面的 192.168.1.100 替换为你的实际 IP 地址
VITE_API_BASE_URL=http://192.168.1.100:8000/api
VITE_WS_BASE_URL=ws://192.168.1.100:8000
```

### 第 3 步: 启动项目

```bash
# 启动后端
cd backend
python main.py

# 启动前端（新终端）
cd user_frontend
npm run dev
```

## 🌐 访问地址

启动后会显示:
```
➜  Local:   http://localhost:5173/
➜  Network: http://192.168.1.100:5173/
```

- **本机访问**: http://localhost:5173/
- **手机/其他设备**: http://192.168.1.100:5173/

## ⚠️ 重要提示

### 1. 后端 CORS 配置
确保 `backend/main.py` 中允许你的 IP:

```python
app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://localhost:5173",
        "http://192.168.1.100:5173",  # 添加你的 IP
    ],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
```

### 2. 防火墙设置
如果无法访问，可能需要允许端口 5173:

**Windows**: 控制面板 → Windows Defender 防火墙 → 高级设置 → 入站规则 → 新建规则 → 端口 5173

### 3. 同一网络
确保访问设备和服务器在同一局域网（同一 WiFi）

## 📚 详细文档

- `user_frontend/IP_ACCESS_GUIDE.md` - 详细使用指南
- `user_frontend/IP_ACCESS_SETUP.md` - 完整配置说明

## 🐛 遇到问题？

1. 检查 IP 地址是否正确
2. 确认防火墙允许端口 5173
3. 确认设备在同一局域网
4. 查看浏览器控制台错误信息
5. 重启开发服务器

## ✨ 就这么简单！

现在你可以在手机或其他设备上访问你的项目了！
