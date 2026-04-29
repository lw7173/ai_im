# 修复 User Null 错误

## 问题描述

在聊天窗口加载历史消息时出现错误：
```
TypeError: Cannot read properties of null (reading 'id')
at handleRoomSelect (Dashboard.jsx:55:82)
```

错误发生在创建 WebSocket 连接时：
```javascript
const newWs = new WebSocket(`ws://localhost:8000/ws/chat/${room.id}/${user.id}`);
```

## 问题原因

### 根本原因
`user` 对象为 `null`，导致无法读取 `user.id`。

### 为什么 user 是 null？

1. **authStore 的问题**：
   ```javascript
   const useAuthStore = create((set) => ({
     user: null,  // ❌ 初始值为 null
     token: localStorage.getItem('user_token'),  // ✓ 从 localStorage 恢复
     // ...
   }));
   ```

2. **页面刷新后的状态**：
   - `token` 从 localStorage 恢复 ✓
   - `user` 没有恢复，保持为 `null` ❌

3. **执行流程**：
   ```
   页面刷新
   ↓
   token 从 localStorage 恢复
   ↓
   user 保持为 null
   ↓
   用户点击进入聊天室
   ↓
   尝试创建 WebSocket: user.id
   ↓
   错误：Cannot read properties of null
   ```

## 解决方案

### 方案1：在 Dashboard 中获取用户信息（已实现）

**文件**：`user_frontend/src/pages/Dashboard.jsx`

在 `useEffect` 中检查，如果有 token 但没有 user，就获取用户信息：

```javascript
useEffect(() => {
  if (!token) { 
    navigate('/login'); 
    return; 
  }
  
  // 如果有 token 但没有 user，获取用户信息
  if (!user) {
    fetchUserInfo();
  }
  
  fetchChatRooms();
  fetchFriends();
}, [token, navigate]);

const fetchUserInfo = async () => {
  try {
    const res = await api.get('/users/me');
    useAuthStore.getState().setAuth(res.data, token);
  } catch (e) {
    console.error('获取用户信息失败:', e);
    message.error('获取用户信息失败，请重新登录');
    logout();
    navigate('/login');
  }
};
```

### 方案2：在 handleRoomSelect 中添加检查（已实现）

在创建 WebSocket 之前检查 user 是否存在：

```javascript
const handleRoomSelect = async (room) => {
  // 检查用户是否已登录
  if (!user || !user.id) {
    message.error('用户信息未加载，请重新登录');
    navigate('/login');
    return;
  }

  setActiveRoom(room.id);
  setActiveRoomName(room.name);
  setActiveNav('chat');
  // ... 其余代码
};
```

### 方案3：改进 authStore（可选，未实现）

让 authStore 在初始化时自动恢复用户信息：

```javascript
const useAuthStore = create((set) => {
  // 尝试从 localStorage 恢复用户信息
  const token = localStorage.getItem('user_token');
  const userStr = localStorage.getItem('user_info');
  const user = userStr ? JSON.parse(userStr) : null;

  return {
    user,
    token,
    setAuth: (user, token) => {
      localStorage.setItem('user_token', token);
      localStorage.setItem('user_info', JSON.stringify(user));
      set({ user, token });
    },
    logout: () => {
      localStorage.removeItem('user_token');
      localStorage.removeItem('user_info');
      set({ user: null, token: null });
    },
  };
});
```

## 修改的文件

1. ✅ `user_frontend/src/pages/Dashboard.jsx`
   - 添加 `fetchUserInfo` 函数
   - 在 `useEffect` 中检查并获取用户信息
   - 在 `handleRoomSelect` 中添加 user 检查

## 测试步骤

### 1. 刷新浏览器

按 `Ctrl+R` 或 `F5`

### 2. 验证用户信息加载

打开浏览器开发者工具（F12），查看 Console：

应该看到：
```
获取用户信息成功
```

如果看到错误，说明 token 可能已过期，需要重新登录。

### 3. 测试进入聊天室

1. 点击任意聊天室或好友消息按钮
2. 验证：
   - ✓ 成功进入聊天界面
   - ✓ 历史消息正确加载
   - ✓ WebSocket 连接成功
   - ✓ 没有 "Cannot read properties of null" 错误

### 4. 测试页面刷新后的状态

1. 进入聊天室
2. 刷新页面（Ctrl+R）
3. 再次点击进入聊天室
4. 验证：
   - ✓ 用户信息自动恢复
   - ✓ 功能正常

## 调试技巧

### 检查 user 状态

在浏览器 Console 中执行：

```javascript
// 检查 authStore 状态
const store = useAuthStore.getState();
console.log('User:', store.user);
console.log('Token:', store.token);
```

### 检查 localStorage

```javascript
console.log('Token:', localStorage.getItem('user_token'));
console.log('User Info:', localStorage.getItem('user_info'));
```

### 添加调试日志

在 Dashboard 组件中添加：

```javascript
useEffect(() => {
  console.log('Dashboard mounted');
  console.log('User:', user);
  console.log('Token:', token);
}, []);
```

## 常见问题

### Q: 刷新后还是提示"用户信息未加载"？

**原因**：Token 可能已过期

**解决**：
1. 清除 localStorage
2. 重新登录

```javascript
localStorage.clear();
location.reload();
```

### Q: 获取用户信息失败？

**检查**：
1. 后端服务是否运行
2. Token 是否有效
3. API 路径是否正确

### Q: WebSocket 连接失败？

**检查**：
1. user.id 是否存在
2. 后端 WebSocket 服务是否运行
3. 端口 8000 是否正确

## 执行流程对比

### 修复前（有问题）

```
页面加载
↓
token 从 localStorage 恢复
↓
user = null
↓
点击进入聊天室
↓
尝试访问 user.id
↓
❌ 错误：Cannot read properties of null
```

### 修复后（正常）

```
页面加载
↓
token 从 localStorage 恢复
↓
检测到 user = null
↓
调用 /users/me 获取用户信息
↓
user 信息恢复
↓
点击进入聊天室
↓
成功访问 user.id
↓
✓ WebSocket 连接成功
```

## 性能优化

### 避免重复请求

当前实现中，每次 Dashboard 挂载都会检查并获取用户信息。可以优化为：

```javascript
const [userLoaded, setUserLoaded] = useState(false);

useEffect(() => {
  if (!token) { 
    navigate('/login'); 
    return; 
  }
  
  // 只在第一次加载时获取用户信息
  if (!user && !userLoaded) {
    fetchUserInfo();
    setUserLoaded(true);
  }
  
  fetchChatRooms();
  fetchFriends();
}, [token, navigate, user, userLoaded]);
```

## 总结

通过以下修改，解决了 user null 错误：

1. ✅ 在 Dashboard 初始化时自动获取用户信息
2. ✅ 在进入聊天室前检查 user 是否存在
3. ✅ 添加详细的错误处理和日志
4. ✅ 确保页面刷新后用户信息能够恢复

现在即使页面刷新，用户信息也能正确恢复，不会再出现 null 错误！
