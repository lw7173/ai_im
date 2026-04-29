# 环境变量配置 - 快速参考

## 🎯 一分钟快速配置

### 使用自动配置脚本（最简单）

```bash
# 双击运行
update_env.bat

# 按提示输入后端地址
# 例如: 140.3.181.9 或 localhost
```

### 手动配置

**user_frontend/.env.development**:
```env
VITE_API_BASE_URL=http://你的IP:8000/api
VITE_WS_BASE_URL=ws://你的IP:8000
```

**admin_frontend/.env.development**:
```env
VITE_API_BASE_URL=http://你的IP:8000/api
VITE_API_HOST=http://你的IP:8000
```

## 📝 配置后必做

1. **重启服务器** (Ctrl+C 然后 npm run dev)
2. **清除缓存** (Ctrl+Shift+Delete)
3. **测试功能**

## 🔍 快速验证

浏览器控制台（F12）运行：
```javascript
console.log(import.meta.env.VITE_API_BASE_URL);
```

## 📁 配置文件位置

```
user_frontend/.env.development   ← 用户前端配置
admin_frontend/.env.development  ← 管理后台配置
```

## 🚀 访问地址

- 用户前端: http://localhost:5173/
- 管理后台: http://localhost:5174/
- 后端 API: http://localhost:8000/

## 📚 详细文档

- `ENV_CONFIG_GUIDE.md` - 完整配置指南
- `ENV_MIGRATION_SUMMARY.md` - 配置总结
- `update_env.bat` - 自动配置脚本

## ⚡ 常用命令

```bash
# 启动用户前端
cd user_frontend && npm run dev

# 启动管理后台
cd admin_frontend && npm run dev

# 启动后端
cd backend && python main.py

# 获取 IP 地址
ipconfig
```

## ✅ 配置完成标志

- [ ] 环境变量文件已创建
- [ ] 地址已修改为正确值
- [ ] 服务器已重启
- [ ] 浏览器缓存已清除
- [ ] 功能测试通过

---

**就这么简单！** 🎉
