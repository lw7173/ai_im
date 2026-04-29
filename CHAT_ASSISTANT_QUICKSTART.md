# 对话助手快速启动指南

## 功能说明

对话助手是管理端的智能查询工具,可以通过自然语言查询聊天消息数据。

## 快速开始

### 1. 启动后端服务

确保后端服务正在运行:

```bash
cd backend
python main.py
```

### 2. 启动管理前端

```bash
cd admin_frontend
npm run dev
```

### 3. 访问对话助手

1. 打开浏览器访问: http://localhost:5174
2. 使用管理员账号登录
3. 点击左侧导航栏的"对话助手"

### 4. 开始查询

在输入框中输入查询,例如:

- "查询今天的所有消息"
- "统计每个用户的消息数量"
- "查找包含'天气'的消息"

## 示例查询

### 基础查询
```
查询最近10条消息
```

### 统计分析
```
统计每个聊天室的消息数量
```

### 关键词搜索
```
查找包含'帮助'关键词的消息
```

### 时间范围
```
查询昨天发送的所有消息
```

## 技术架构

### 后端
- **文件**: `backend/api/chat_assistant.py`
- **路由**: `/api/chat-assistant/chat`
- **功能**: 
  - SQL查询生成
  - 安全执行
  - 流式输出

### 前端
- **组件**: `admin_frontend/src/components/ChatAssistant.jsx`
- **样式**: `admin_frontend/src/components/ChatAssistant.css`
- **功能**:
  - 对话界面
  - 流式消息接收
  - 工具调用可视化

## 数据库表

可查询的主要表:
- `users` - 用户信息
- `messages` - 聊天消息
- `chat_rooms` - 聊天室
- `room_members` - 聊天室成员
- `digital_employees` - 数字员工

## 安全机制

- ✅ 只允许SELECT查询
- ✅ 禁止数据修改操作
- ✅ 查询结果限制100条
- ✅ 关键词过滤

## 常见问题

**Q: 查询失败怎么办?**
A: 检查查询描述是否清晰,尝试使用更具体的条件。

**Q: 可以修改数据吗?**
A: 不可以,只支持查询操作。

**Q: 支持哪些模型?**
A: 支持所有在"大模型管理"中配置的模型。

## 下一步

- 查看完整文档: `CHAT_ASSISTANT_GUIDE.md`
- 配置AI模型: 管理后台 > 大模型管理
- 查看数据库结构: `backend/models.py`

## 更新内容

本次更新添加了以下文件:

### 后端
- `backend/api/chat_assistant.py` - 对话助手API
- 修改 `backend/main.py` - 注册新路由

### 前端
- `admin_frontend/src/components/ChatAssistant.jsx` - 对话助手组件
- `admin_frontend/src/components/ChatAssistant.css` - 样式文件
- 修改 `admin_frontend/src/pages/AdminDashboard_new.jsx` - 添加导航项

### 文档
- `CHAT_ASSISTANT_GUIDE.md` - 完整使用指南
- `CHAT_ASSISTANT_QUICKSTART.md` - 快速启动指南

## 测试建议

1. **基础查询测试**
   - 查询所有消息
   - 查询特定用户的消息
   - 查询特定时间范围的消息

2. **统计分析测试**
   - 统计消息数量
   - 统计用户活跃度
   - 统计聊天室活跃度

3. **关键词搜索测试**
   - 搜索包含特定关键词的消息
   - 搜索敏感消息
   - 搜索特定类型的消息

4. **错误处理测试**
   - 尝试执行非SELECT语句
   - 尝试使用禁止的关键词
   - 测试查询超时情况

## 性能优化建议

1. **使用索引**: 确保常用查询字段有索引
2. **限制结果**: 使用LIMIT限制返回数量
3. **时间范围**: 添加时间范围条件
4. **缓存**: 考虑缓存常用查询结果

## 安全建议

1. **权限控制**: 只允许管理员访问
2. **SQL注入防护**: 使用参数化查询
3. **查询审计**: 记录所有查询操作
4. **结果限制**: 限制返回数据量

## 联系支持

如有问题,请查看:
- 完整文档: `CHAT_ASSISTANT_GUIDE.md`
- 后端日志: 检查控制台输出
- 前端日志: 检查浏览器控制台
