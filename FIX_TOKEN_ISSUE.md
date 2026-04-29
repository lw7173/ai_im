# Token 401 错误修复指南

## 问题描述

所有 API 请求返回 401 未授权错误：
```
Failed to load resource: the server responded with a status of 401 (Unauthorized)
```

## 问题原因

Token 存储的 key 不一致：
- `authStore.js` 使用 `token`
- `api.js` 使用 `user_token`
- `Login.jsx` 保存为 `user_token`

导致登录后保存的 token 无法被 API 拦截器读取。

## 解决方案

已修复 `user_frontend/src/store/authStore.js`，统一使用 `user_token` 作为 key。

## 修复步骤

### 1. 清除浏览器缓存

打开浏览器开发者工具（F12），执行以下操作：

#### 方法1：使用控制台清除
在 Console 标签中执行：
```javascript
// 清除所有旧的 token
localStorage.removeItem('token');
localStorage.removeItem('admin_token');
localStorage.removeItem('user_token');

// 验证清除成功
console.log('token:', localStorage.getItem('token'));
console.log('admin_token:', localStorage.getItem('admin_token'));
console.log('user_token:', localStorage.getItem('user_token'));
// 应该都显示 null
```

#### 方法2：使用 Application 面板
1. 打开 Application 标签
2. 展开左侧 Storage > Local Storage
3. 点击你的网站域名（如 `http://localhost:5173`）
4. 在右侧找到并删除所有 token 相关的项：
   - `token`
   - `admin_token`
   - `user_token`

#### 方法3：清除所有站点数据
1. 打开 Application 标签
2. 点击左侧 "Clear storage"
3. 勾选 "Local storage"
4. 点击 "Clear site data"

### 2. 刷新页面

清除缓存后，刷新页面（Ctrl+R 或 F5）

### 3. 重新登录

1. 访问 `http://localhost:5173`
2. 使用测试账号登录：
   - 用户名：`zhangsan`
   - 密码：`123456`
3. 登录成功后会自动跳转到 Dashboard

### 4. 验证修复

打开浏览器控制台，执行：
```javascript
console.log('user_token:', localStorage.getItem('user_token'));
```

应该看到一个 JWT token，类似：
```
user_token: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

### 5. 测试功能

尝试以下操作，确认不再出现 401 错误：
- 查看聊天室列表
- 查看好友列表
- 添加好友
- 进入联系人页面

## 验证清单

- [ ] 清除了浏览器 localStorage
- [ ] 刷新了页面
- [ ] 重新登录成功
- [ ] localStorage 中有 `user_token`
- [ ] 聊天室列表加载成功
- [ ] 好友列表加载成功
- [ ] 添加好友功能正常
- [ ] 不再出现 401 错误

## 技术细节

### 修改前
```javascript
// authStore.js
token: localStorage.getItem('token'),  // ❌ 使用 'token'
setAuth: (user, token) => {
  localStorage.setItem('token', token);  // ❌ 保存为 'token'
}

// api.js
const token = localStorage.getItem('user_token');  // ✓ 读取 'user_token'

// Login.jsx
localStorage.setItem('user_token', token);  // ✓ 保存为 'user_token'
```

**结果：** 登录时保存为 `user_token`，但 authStore 读取的是 `token`，导致不一致。

### 修改后
```javascript
// authStore.js
token: localStorage.getItem('user_token'),  // ✓ 使用 'user_token'
setAuth: (user, token) => {
  localStorage.setItem('user_token', token);  // ✓ 保存为 'user_token'
}

// api.js
const token = localStorage.getItem('user_token');  // ✓ 读取 'user_token'

// Login.jsx
localStorage.setItem('user_token', token);  // ✓ 保存为 'user_token'
```

**结果：** 所有地方统一使用 `user_token`，保证一致性。

## 为什么会出现这个问题？

1. **初始实现**：authStore 使用 `token` 作为 key
2. **登录修复**：为了修复登录 401 问题，在 Login.jsx 中改为先保存 `user_token`
3. **API 修复**：api.js 也改为读取 `user_token`
4. **遗漏**：忘记同步修改 authStore.js

## 预防措施

为了避免类似问题，建议：

1. **使用常量**：定义一个常量文件
```javascript
// constants.js
export const TOKEN_KEY = 'user_token';
```

2. **统一引用**：所有地方都引用这个常量
```javascript
import { TOKEN_KEY } from './constants';
localStorage.setItem(TOKEN_KEY, token);
localStorage.getItem(TOKEN_KEY);
```

3. **代码审查**：修改 token 相关代码时，检查所有使用的地方

## 常见问题

### Q: 清除缓存后还是 401？
A: 确保：
1. 已经刷新页面
2. 重新登录
3. 检查 Network 标签，确认请求头中有 `Authorization: Bearer {token}`

### Q: 登录成功但立即 401？
A: 检查：
1. Token 是否正确保存到 localStorage
2. api.js 拦截器是否正确读取 token
3. 后端服务是否正常运行

### Q: 管理端也有同样问题？
A: 管理端使用 `admin_token`，需要单独检查：
1. `admin_frontend/src/store/authStore.js` 使用 `admin_token`
2. `admin_frontend/src/services/api.js` 读取 `admin_token`
3. `admin_frontend/src/pages/Login.jsx` 保存 `admin_token`

## 完成

按照以上步骤操作后，401 错误应该已经解决。如果还有问题，请检查：
1. 后端服务是否运行
2. 网络请求是否正常
3. Token 是否过期（默认30分钟）
