# 登录 401 错误修复说明

## 问题描述

前端登录时：
1. `/login` 接口返回 200，成功获取 token
2. `/me` 接口返回 401 未授权错误

## 问题原因

### 请求流程分析

```javascript
// 1. 登录获取 token
const res = await api.post('/users/login', formData);
const token = res.data.access_token;

// 2. 立即请求用户信息，手动设置 Authorization header
const userRes = await api.get('/users/me', {
  headers: { Authorization: `Bearer ${token}` },
});

// 3. 保存认证信息
setAuth(userRes.data, token);
```

### 问题所在

在 `admin_frontend/src/services/api.js` 中有一个请求拦截器：

```javascript
api.interceptors.request.use((config) => {
  const token = localStorage.getItem('admin_token');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});
```

**执行顺序：**
1. 调用 `/users/login` 获取 token ✓
2. 调用 `/users/me`，手动设置 `Authorization: Bearer {token}`
3. **拦截器执行**，从 localStorage 读取 token
4. 此时 localStorage 中**没有 token**（因为 `setAuth` 还没调用）
5. 拦截器可能覆盖或不设置 Authorization header
6. 后端收到请求时没有有效的 Authorization header
7. 返回 401 错误

## 解决方案

### 修改前端登录逻辑

在调用 `/users/me` 之前，先将 token 保存到 localStorage：

```javascript
const onLogin = async (values) => {
  setLoading(true);
  try {
    const formData = new URLSearchParams();
    formData.append('username', values.username);
    formData.append('password', values.password);

    // 1. 登录获取 token
    const res = await api.post('/users/login', formData);
    const token = res.data.access_token;

    // 2. 先保存 token 到 localStorage
    localStorage.setItem('admin_token', token);

    // 3. 请求用户信息（拦截器会自动从 localStorage 读取 token）
    const userRes = await api.get('/users/me');

    // 4. 验证管理员权限
    if (!userRes.data.is_admin) {
      message.error('拒绝访问，仅限管理员。');
      localStorage.removeItem('admin_token'); // 清除 token
      return;
    }

    // 5. 保存认证信息到 store
    setAuth(userRes.data, token);
    message.success('管理员登录成功');
    navigate('/dashboard');
  } catch (error) {
    console.error('登录错误:', error);
    message.error('登录失败，请检查账号和密码');
    localStorage.removeItem('admin_token'); // 清除可能存在的 token
  } finally {
    setLoading(false);
  }
};
```

## 修改的文件

1. `admin_frontend/src/pages/Login.jsx` - 管理端登录页面
2. `user_frontend/src/pages/Login.jsx` - 用户端登录页面

## 测试步骤

1. 启动后端服务器：
   ```bash
   cd backend
   ./venv/Scripts/python.exe main.py
   ```

2. 启动管理端前端：
   ```bash
   cd admin_frontend
   npm run dev
   ```

3. 访问 `http://localhost:5173`

4. 使用以下凭据登录：
   - 用户名: `admin`
   - 密码: `123456`

5. 应该能成功登录并跳转到管理后台

## 其他可能的解决方案

### 方案2：修改拦截器逻辑

不推荐，但也可以修改拦截器，只在 localStorage 有 token 时才设置：

```javascript
api.interceptors.request.use((config) => {
  // 如果请求已经手动设置了 Authorization，不要覆盖
  if (!config.headers.Authorization) {
    const token = localStorage.getItem('admin_token');
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
  }
  return config;
});
```

### 方案3：创建不带拦截器的 axios 实例

为登录请求创建单独的 axios 实例：

```javascript
const authApi = axios.create({
  baseURL: 'http://localhost:8000/api',
});

// 登录时使用 authApi
const res = await authApi.post('/users/login', formData);
const userRes = await authApi.get('/users/me', {
  headers: { Authorization: `Bearer ${token}` },
});
```

## 总结

问题的根本原因是**请求拦截器和手动设置 header 的时序冲突**。通过在调用 `/users/me` 之前先保存 token 到 localStorage，让拦截器能够正确读取并设置 Authorization header，从而解决了 401 错误。
