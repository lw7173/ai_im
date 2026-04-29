# 数字员工聊天功能完整实现

## 功能概述

用户可以在群组中添加数字员工，并通过 @数字员工名称 的方式与其互动，数字员工会根据配置的 AI 模型和系统提示词自动回复。

## 功能特性

### 1. 创建群组时添加数字员工
- 在创建群组的 Modal 中，可以同时选择好友和数字员工
- 数字员工使用特殊的橙红色渐变头像和 "AI" 徽章标识

### 2. 向现有群组添加数字员工
- 群主可以通过"添加成员"功能添加数字员工
- 支持同时添加多个数字员工

### 3. 聊天界面显示数字员工
- 右侧成员列表分为"群成员"和"数字员工"两个部分
- 数字员工显示在线状态
- 提示用户如何 @数字员工

### 4. @数字员工自动回复
- 用户在消息中 @数字员工名称（如 @客服小智）
- 系统自动调用对应数字员工的 AI 模型生成回复
- 数字员工的回复会显示特殊样式（橙黄色背景）

## 实现细节

### 后端实现

#### 1. 数据库模型（backend/models.py）

```python
class RoomEmployee(Base):
    """聊天室中的数字员工"""
    __tablename__ = "room_employees"
    id = Column(Integer, primary_key=True, index=True)
    room_id = Column(Integer, ForeignKey("chat_rooms.id"))
    employee_id = Column(Integer, ForeignKey("digital_employees.id"))
    
    room = relationship("ChatRoom")
    employee = relationship("DigitalEmployee")
```

#### 2. API 接口

##### 2.1 获取数字员工列表（公开）
```
GET /api/ai-agents/employees/public
```

##### 2.2 添加数字员工到聊天室
```
POST /api/chatrooms/{room_id}/add_employee/{employee_id}
```

##### 2.3 获取聊天室中的数字员工
```
GET /api/chatrooms/{room_id}/employees
```

##### 2.4 数字员工回复消息
```
POST /api/chatrooms/{room_id}/employee_reply
Body: {
  "employee_id": 1,
  "message": "@客服小智 你好",
  "user_name": "张三"
}
```

#### 3. 消息存储机制

- 普通用户消息：`sender_id` 为正数（用户 ID）
- 数字员工消息：`sender_id` 为负数（-employee_id）
- 通过 `sender_id` 的正负来区分消息来源

#### 4. AI 回复流程

1. 检测用户消息中是否 @了数字员工
2. 验证数字员工是否在该聊天室中
3. 获取数字员工的 AI 模型配置
4. 调用 AI 模型 API 生成回复
5. 将回复保存到数据库
6. 通过 WebSocket 广播给所有在线成员

### 前端实现

#### 1. GroupsView 组件修改

**状态管理：**
```javascript
const [digitalEmployees, setDigitalEmployees] = useState([]);
const [selectedEmployees, setSelectedEmployees] = useState([]);
```

**获取数字员工列表：**
```javascript
const fetchDigitalEmployees = async () => {
  const res = await api.get('/ai-agents/employees/public');
  setDigitalEmployees(res.data);
};
```

**创建群组时添加数字员工：**
```javascript
const handleCreate = async (values) => {
  // 创建群组
  const response = await api.post('/chatrooms/', { 
    name: values.name,
    member_ids: selectedMembers 
  });
  
  // 添加数字员工
  for (const employeeId of selectedEmployees) {
    await api.post(`/chatrooms/${roomId}/add_employee/${employeeId}`);
  }
};
```

#### 2. Dashboard 组件修改

**加载数字员工列表：**
```javascript
const handleRoomSelect = async (room) => {
  // 加载房间成员
  const membersRes = await api.get(`/chatrooms/${room.id}/members`);
  setRoomMembers(membersRes.data);
  
  // 加载数字员工
  const employeesRes = await api.get(`/chatrooms/${room.id}/employees`);
  setRoomEmployees(employeesRes.data);
};
```

**检测 @数字员工并触发回复：**
```javascript
const sendMessage = async () => {
  ws.send(inputValue);
  
  // 检测 @数字员工
  const mentionPattern = /@(\S+)/g;
  const mentions = [...inputValue.matchAll(mentionPattern)];
  
  for (const match of mentions) {
    const mentionedName = match[1];
    const employee = roomEmployees.find(emp => emp.name === mentionedName);
    
    if (employee) {
      await api.post(`/chatrooms/${activeRoom}/employee_reply`, {
        employee_id: employee.id,
        message: inputValue,
        user_name: user?.username
      });
    }
  }
};
```

**显示数字员工成员：**
```jsx
{roomEmployees.length > 0 && (
  <div className="db-chat-section">
    <div className="db-chat-section-header">
      <span className="db-chat-section-title">
        数字员工 ({roomEmployees.length})
      </span>
    </div>
    <div className="db-member-list">
      {roomEmployees.map(employee => (
        <div key={employee.id} className="db-member-item db-employee-item">
          <div className="db-member-avatar db-employee-avatar">
            {/* AI 图标 */}
          </div>
          <div className="db-member-info">
            <div className="db-member-name">{employee.name}</div>
            <div className="db-employee-badge-small">AI助手</div>
          </div>
          <div className="db-employee-status">在线</div>
        </div>
      ))}
    </div>
    <div className="db-employee-hint">
      💡 使用 @{roomEmployees[0]?.name} 来呼叫数字员工
    </div>
  </div>
)}
```

**数字员工消息样式：**
```jsx
<div className={`db-msg-bubble ${msg.is_employee ? 'db-msg-bubble-employee' : ''}`}>
  <div className="db-msg-sender">
    {msg.is_employee && <AIIcon />}
    {msg.sender_name}
    {msg.is_employee && <span className="db-ai-badge">AI</span>}
  </div>
  <div>{msg.content}</div>
</div>
```

#### 3. CSS 样式

**数字员工成员项：**
```css
.db-employee-item {
  background: linear-gradient(135deg, #fef3c7, #fed7aa);
  border: 1px solid #fbbf24;
}

.db-employee-avatar {
  background: linear-gradient(135deg, #f59e0b, #ef4444) !important;
}
```

**数字员工消息：**
```css
.db-msg-bubble-employee {
  background: linear-gradient(135deg, #fef3c7, #fed7aa);
  border: 1px solid #fbbf24;
  color: #78350f;
}

.db-ai-badge {
  background: linear-gradient(135deg, #f59e0b, #ef4444);
  color: white;
  font-size: 9px;
  padding: 2px 5px;
  border-radius: 3px;
}
```

## 使用流程

### 1. 管理员配置数字员工

1. 登录管理后台
2. 进入"大模型管理"，添加 AI 模型配置
3. 进入"工具管理"，配置可用工具
4. 进入"数字员工管理"，创建数字员工：
   - 名称：客服小智
   - 模型：选择已配置的 AI 模型
   - 系统提示词：定义数字员工的角色和行为
   - 工具：选择可用工具

### 2. 用户创建群组并添加数字员工

1. 登录用户前端
2. 进入"群组"页面
3. 点击"创建聊天室"
4. 输入群组名称
5. 选择要邀请的好友
6. 选择要添加的数字员工
7. 点击"创建聊天室"

### 3. 向现有群组添加数字员工

1. 进入群组页面
2. 点击群组卡片上的"添加成员"按钮
3. 在"选择数字员工"部分选择数字员工
4. 点击"添加成员"

### 4. 与数字员工互动

1. 进入聊天室
2. 在右侧查看数字员工列表
3. 在消息中输入 @数字员工名称 加上问题
   - 例如：`@客服小智 请问营业时间是什么？`
4. 数字员工会自动回复
5. 数字员工的回复会显示特殊的橙黄色样式

## 数据库迁移

运行以下脚本创建 `room_employees` 表：

```bash
cd backend
python migrate_add_room_employees.py
```

## 测试场景

### 场景 1：创建群组时添加数字员工

1. 点击"创建聊天室"
2. 输入名称"技术支持群"
3. 选择数字员工"客服小智"
4. 创建成功
5. 进入聊天室，右侧应显示数字员工

### 场景 2：@数字员工获取回复

1. 进入包含数字员工的聊天室
2. 输入消息：`@客服小智 你好，请介绍一下自己`
3. 发送消息
4. 等待数字员工回复
5. 数字员工的回复应显示橙黄色背景和 AI 徽章

### 场景 3：多个数字员工协作

1. 向群组添加多个数字员工
2. @不同的数字员工提问
3. 验证每个数字员工都能正确回复

### 场景 4：权限测试

1. 非群主尝试添加数字员工
2. 应收到权限错误提示

## 注意事项

### 1. AI 模型配置

- 确保管理后台已配置可用的 AI 模型
- API Key 必须有效
- Base URL 必须正确

### 2. 系统提示词

数字员工的行为完全由系统提示词决定，建议包含：
- 角色定义
- 回复风格
- 可用工具说明
- 限制和边界

示例：
```
你是一个专业的客服助手，名叫小智。你的职责是：
1. 回答用户关于产品和服务的问题
2. 用友好、专业的语气交流
3. 当遇到无法回答的问题时，建议用户联系人工客服
4. 保持简洁，避免冗长的回复
```

### 3. 性能考虑

- AI 模型调用可能需要几秒钟
- 建议设置合理的超时时间（30秒）
- 考虑添加"正在输入..."提示

### 4. 错误处理

- AI API 调用失败时的降级策略
- 网络超时的处理
- 用户友好的错误提示

### 5. 消息标识

- 使用负数 `sender_id` 标识数字员工消息
- 前端通过 `is_employee` 字段判断消息类型
- 确保消息列表正确显示发送者名称

## 未来扩展

### 1. 智能触发

- 不需要 @，数字员工自动检测相关问题
- 基于关键词自动触发
- 多轮对话支持

### 2. 工具调用

- 数字员工可以调用配置的工具
- 实时查询天气、计算等
- 与外部系统集成

### 3. 学习和优化

- 记录数字员工的回复质量
- 用户反馈机制
- 自动优化系统提示词

### 4. 多模态支持

- 支持图片、文件等多媒体消息
- 语音转文字
- 文字转语音

### 5. 数字员工管理

- 群主可以配置数字员工的触发条件
- 设置数字员工的活跃时间
- 数字员工使用统计

## 相关文件

### 后端
- `backend/models.py` - 数据库模型
- `backend/api/chatrooms.py` - 聊天室 API
- `backend/api/ai_agents.py` - 数字员工 API
- `backend/migrate_add_room_employees.py` - 数据库迁移

### 前端
- `user_frontend/src/components/GroupsView.jsx` - 群组管理
- `user_frontend/src/components/GroupsView.css` - 群组样式
- `user_frontend/src/pages/Dashboard.jsx` - 聊天界面
- `user_frontend/src/pages/Dashboard.css` - 聊天样式

## 总结

通过这个功能，用户可以：
- ✅ 在群组中添加 AI 助手
- ✅ 通过 @方式与 AI 互动
- ✅ 获得智能化的自动回复
- ✅ 实现人机协作
- ✅ 提高工作效率

数字员工功能为用户提供了 24/7 的智能支持，是 AI 客服系统的核心功能之一。
