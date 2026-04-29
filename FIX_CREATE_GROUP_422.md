# 修复创建群组 422 错误

## 问题描述
创建群组时出现 422 错误：
```
POST http://localhost:8000/api/chatrooms/?member_ids=1 422 (Unprocessable Entity)
```

## 问题原因
前端使用查询参数发送 `member_ids` 列表（格式：`?member_ids=1&member_ids=2`），但 FastAPI 无法正确解析查询参数中的列表类型。

## 解决方案
将 `member_ids` 改为通过 POST body 发送。

### 后端修改

1. **修改 `backend/schemas.py`**
   - 在 `ChatRoomCreate` schema 中添加 `member_ids` 字段

2. **修改 `backend/api/chatrooms.py`**
   - 移除 `create_chatroom` 函数的 `member_ids` 查询参数
   - 改为从 `room.member_ids` 获取成员列表

### 前端修改

3. **修改 `user_frontend/src/components/GroupsView.jsx`**
   - 将 `member_ids` 放入 POST body 中发送
   - 请求格式：`api.post('/chatrooms/', { name: '群组名', member_ids: [1, 2, 3] })`

## 测试步骤

1. 启动后端服务
2. 启动用户前端
3. 登录用户账号（如 admin/123456）
4. 进入"群组"页面
5. 点击"创建聊天室"
6. 输入群组名称
7. 选择要邀请的好友
8. 点击"创建聊天室"
9. 应该成功创建并显示成功提示

## 预期结果
- 创建群组成功，返回 200 状态码
- 选中的好友自动加入群组
- 群组列表自动刷新显示新创建的群组
