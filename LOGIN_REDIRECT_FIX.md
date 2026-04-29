# 登录跳转修复说明

## 修复内容

修复了 admin_frontend 和 user_frontend 两个项目的登录验证逻辑，当检测到未登录（401 错误）时，自动跳转到登录页面，而不是显示错误信息。

## 修改的文件

### 1. admin_frontend/src/services/api.js

添加了响应拦截器，处理 401 未授权错误：

```javascript
// 响应拦截器：处理 401 未授权错误
api.interceptors.response.use(
  (response) => {
    // 请求成功，直接返回响应
    return response;
  },
  (error) => {
    // 请求失败，检查是否是 401 错误
    if (error.response && error.response.status === 401) {
      // 清除本地存储的 token
      localStorage.removeItem('admin_token');
      
      // 跳转到登录页面
      window.location.href = '/login';
    }
    
    // 返回错误，让调用方可以继续处理
    return Promise.reject(error);
  }
);
```

### 2. user_frontend/src/services/api.js

同样添加了响应拦截器，处理 401 未授权错误：

```javascript
// 响应拦截器：处理 401 未授权错误
api.interceptors.response.use(
  (response) => {
    // 请求成功，直接返回响应
    return response;
  },
  (error) => {
    // 请求失败，检查是否是 401 错误
    if (error.response && error.response.status === 401) {
      // 清除本地存储的 token
      localStorage.removeItem('user_token');
      
      // 跳转到登录页面
      window.location.href = '/login';
    }
    
    // 返回错误，让调用方可以继续处理
    return Promise.reject(error);
  }
);
```

## 工作原理

### 1. 请求拦截器（已有）
- 在每个 API 请求前，自动从 localStorage 读取 token
- 将 token 添加到请求头的 Authorization 字段

### 2. 响应拦截器（新增）
- 监听所有 API 响应
- 当响应状态码为 401（未授权）时：
  1. 清除本地存储的 token
  2. 自动跳转到登录页面
  3. 避免显示错误提示

### 3. 路由保护（已有）
- 使用 PrivateRoute 组件保护需要登录的页面
- 检查 token 是否存在，不存在则重定向到登录页面

## 测试场景

### 场景 1：Token 过期
1. 用户已登录，正常使用系统
2. Token 过期后，任何 API 请求返回 401
3. 系统自动清除 token 并跳转到登录页面
4. 用户重新登录即可继续使用

### 场景 2：Token 无效
1. 用户手动修改了 localStorage 中的 token
2. 访问任何需要认证的 API 时返回 401
3. 系统自动清除无效 token 并跳转到登录页面

### 场景 3：未登录直接访问
1. 用户直接访问 `/dashboard` 等受保护的路由
2. PrivateRoute 检测到没有 token
3. 立即重定向到 `/login` 页面

### 场景 4：手动登出
1. 用户点击登出按钮
2. authStore.logout() 清除 token 和用户信息
3. 页面跳转到登录页面

## 用户体验改进

### 修复前
- 用户看到 401 错误提示
- 需要手动刷新页面或点击登录
- 体验不友好

### 修复后
- 检测到未登录自动跳转
- 无需手动操作
- 体验流畅自然

## 技术细节

### Axios 拦截器
```javascript
// 请求拦截器
api.interceptors.request.use(config => {
  // 在请求发送前执行
  return config;
});

// 响应拦截器
api.interceptors.response.use(
  response => {
    // 2xx 状态码触发
    return response;
  },
  error => {
    // 非 2xx 状态码触发
    return Promise.reject(error);
  }
);
```

### 状态管理
- 使用 Zustand 管理认证状态
- token 同时存储在 localStorage 和内存中
- 登出时清除两处的数据

### 路由保护
- 使用 React Router 的 Navigate 组件
- 在渲染前检查认证状态
- 未认证时重定向到登录页面

## 注意事项

1. **Token 存储位置**
   - admin_frontend: `localStorage.getItem('admin_token')`
   - user_frontend: `localStorage.getItem('user_token')`

2. **跳转方式**
   - 使用 `window.location.href = '/login'` 强制刷新页面
   - 确保清除所有状态，避免残留数据

3. **错误处理**
   - 拦截器返回 `Promise.reject(error)`
   - 允许调用方继续处理错误（如显示其他错误信息）

4. **兼容性**
   - 只处理 401 错误
   - 其他错误（如 404、500）正常返回给调用方

## 测试建议

### 1. 测试 Token 过期
```bash
# 1. 正常登录
# 2. 在浏览器控制台修改 token
localStorage.setItem('admin_token', 'invalid_token');
# 3. 刷新页面或执行任何操作
# 4. 应该自动跳转到登录页面
```

### 2. 测试未登录访问
```bash
# 1. 清除 token
localStorage.removeItem('admin_token');
# 2. 直接访问 http://localhost:5173/dashboard
# 3. 应该立即重定向到登录页面
```

### 3. 测试正常登出
```bash
# 1. 正常登录
# 2. 点击登出按钮
# 3. 应该跳转到登录页面
# 4. token 应该被清除
```

## 相关文件

- `admin_frontend/src/services/api.js` - 管理后台 API 配置
- `admin_frontend/src/store/authStore.js` - 管理后台认证状态
- `admin_frontend/src/App.jsx` - 管理后台路由配置
- `user_frontend/src/services/api.js` - 用户前端 API 配置
- `user_frontend/src/store/authStore.js` - 用户前端认证状态
- `user_frontend/src/App.jsx` - 用户前端路由配置

## 总结

通过添加 Axios 响应拦截器，实现了自动检测 401 错误并跳转到登录页面的功能。这样可以提供更好的用户体验，避免用户看到错误提示，同时确保系统的安全性。

修复完成后，两个前端项目都能正确处理未登录状态，自动跳转到登录页面。
