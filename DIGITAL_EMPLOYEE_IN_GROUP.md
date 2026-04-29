# 群组添加数字员工功能

## 功能说明

在用户前端（user-frontend）的群组管理中，用户可以将后台配置好的数字员工添加到群组中，实现人机协作。

## 实现内容

### 1. 后端修改

#### 1.1 数据库模型（backend/models.py）

添加了新的模型 `RoomEmployee` 来存储聊天室和数字员工的关联关系：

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

#### 1.2 API 接口（backend/api/ai_agents.py）

添加了公开的数字员工列表接口：

```python
@router.get("/employees/public", response_model=list[schemas.DigitalEmployeeResponse])
def get_public_employees(db: Session = Depends(get_db)):
    """获取所有数字员工列表（公开接口，普通用户可访问）"""
    return db.query(models.DigitalEmployee).all()
```

#### 1.3 聊天室 API（backend/api/chatrooms.py）

添加了两个新接口：

1. 添加数字员工到聊天室：
```python
@router.post("/{room_id}/add_employee/{employee_id}")
def add_employee_to_room(room_id: int, employee_id: int, ...)
```

2. 获取聊天室中的数字员工列表：
```python
@router.get("/{room_id}/employees")
def get_room_employees(room_id: int, ...)
```

#### 1.4 数据库迁移

创建了迁移脚本 `backend/migrate_add_room_employees.py`：

```bash
cd backend
python migrate_add_room_employees.py
```

### 2. 前端修改

#### 2.1 GroupsView 组件（user_frontend/src/components/GroupsView.jsx）

添加了以下功能：

1. 状态管理：
   - `digitalEmployees`: 存储数字员工列表
   - `selectedEmployees`: 存储选中的数字员工 ID

2. 数据获取：
   - `fetchDigitalEmployees()`: 从后端获取数字员工列表
   - 组件加载时自动获取

3. 添加成员逻辑：
   - 支持同时添加好友和数字员工
   - 分别调用不同的 API 接口

4. UI 改进：
   - 添加成员 Modal 分为两个部分：好友列表和数字员工列表
   - 数字员工使用特殊的头像样式（橙红色渐变）
   - 数字员工显示 "AI" 徽章

#### 2.2 样式（user_frontend/src/components/GroupsView.css）

添加了新样式：

```css
/* 分组标题 */
.gv-section-title {
  font-size: 13px;
  font-weight: 600;
  color: #374151;
  margin-bottom: 12px;
}

/* 数字员工头像 */
.gv-employee-avatar {
  background: linear-gradient(135deg, #f59e0b, #ef4444) !important;
}

/* 数字员工徽章 */
.gv-employee-badge {
  display: inline-block;
  padding: 2px 6px;
  background: linear-gradient(135deg, #f59e0b, #ef4444);
  color: white;
  font-size: 10px;
  font-weight: 700;
  border-radius: 4px;
  margin-left: 6px;
}
```

## 使用流程

### 1. 管理员配置数字员工

1. 登录管理后台（admin_frontend）
2. 进入"数字员工管理"
3. 创建数字员工：
   - 设置名称（如"客服小智"）
   - 选择 AI 模型
   - 配置系统提示词
   - 分配工具

### 2. 用户添加数字员工到群组

1. 登录用户前端（user_frontend）
2. 进入"群组"页面
3. 点击群组卡片上的"添加成员"按钮
4. 在弹出的 Modal 中：
   - 上半部分：选择要添加的好友
   - 下半部分：选择要添加的数字员工
5. 点击"添加成员"按钮完成添加

### 3. 与数字员工互动

添加成功后，数字员工会出现在群组成员列表中，用户可以：
- 在群聊中 @数字员工
- 数字员工会根据配置的系统提示词和工具自动回复
- 实现人机协作

## API 接口说明

### 1. 获取数字员工列表（公开）

```
GET /api/ai-agents/employees/public
```

响应：
```json
[
  {
    "id": 1,
    "name": "客服小智",
    "model_id": 1,
    "system_prompt": "你是一个专业的客服助手...",
    "tool_ids": [1, 2, 3]
  }
]
```

### 2. 添加数字员工到聊天室

```
POST /api/chatrooms/{room_id}/add_employee/{employee_id}
```

权限：仅群主可以添加

响应：
```json
{
  "message": "Employee added successfully",
  "employee_name": "客服小智"
}
```

### 3. 获取聊天室中的数字员工

```
GET /api/chatrooms/{room_id}/employees
```

响应：
```json
[
  {
    "id": 1,
    "name": "客服小智",
    "model_id": 1,
    "system_prompt": "你是一个专业的客服助手...",
    "tool_ids": [1, 2, 3]
  }
]
```

## 数据库表结构

### room_employees 表

| 字段 | 类型 | 说明 |
|------|------|------|
| id | INTEGER | 主键 |
| room_id | INTEGER | 聊天室 ID（外键） |
| employee_id | INTEGER | 数字员工 ID（外键） |

约束：
- `room_id` 和 `employee_id` 组合唯一
- 外键关联到 `chat_rooms` 和 `digital_employees` 表

## 部署步骤

### 1. 运行数据库迁移

```bash
cd backend
python migrate_add_room_employees.py
```

### 2. 重启后端服务

```bash
cd backend
python main.py
```

### 3. 重启前端服务

```bash
cd user_frontend
npm run dev
```

## 测试场景

### 场景 1：添加数字员工到新群组

1. 创建一个新群组
2. 打开"添加成员" Modal
3. 在"选择数字员工"部分选择一个或多个数字员工
4. 点击"添加成员"
5. 验证数字员工是否成功添加

### 场景 2：同时添加好友和数字员工

1. 打开现有群组的"添加成员" Modal
2. 同时选择好友和数字员工
3. 点击"添加成员"
4. 验证好友和数字员工都成功添加

### 场景 3：重复添加检测

1. 尝试添加已经在群组中的数字员工
2. 应该收到"Employee already in the room"错误提示

### 场景 4：权限检查

1. 非群主用户尝试添加数字员工
2. 应该收到"Only owner can add employees"错误提示

## 注意事项

1. **权限控制**
   - 只有群主可以添加数字员工
   - 普通成员只能查看数字员工列表

2. **数据一致性**
   - 添加数字员工前会检查是否已存在
   - 使用数据库约束防止重复添加

3. **用户体验**
   - 数字员工使用特殊的视觉样式（橙红色渐变）
   - 显示 "AI" 徽章便于识别
   - 添加成员时显示总数

4. **错误处理**
   - 所有 API 调用都有错误处理
   - 失败时显示友好的错误提示

## 未来扩展

1. **数字员工状态**
   - 显示数字员工是否在线
   - 显示数字员工的响应速度

2. **数字员工配置**
   - 允许群主为特定群组定制数字员工的行为
   - 设置数字员工的触发条件

3. **数字员工分析**
   - 统计数字员工的使用情况
   - 分析数字员工的回复质量

4. **多数字员工协作**
   - 支持多个数字员工在同一群组中协作
   - 设置数字员工之间的优先级

## 相关文件

### 后端
- `backend/models.py` - 数据库模型
- `backend/api/ai_agents.py` - 数字员工 API
- `backend/api/chatrooms.py` - 聊天室 API
- `backend/migrate_add_room_employees.py` - 数据库迁移脚本

### 前端
- `user_frontend/src/components/GroupsView.jsx` - 群组视图组件
- `user_frontend/src/components/GroupsView.css` - 群组视图样式

## 总结

通过添加数字员工到群组的功能，用户可以：
- 在群聊中引入 AI 助手
- 实现人机协作
- 提高工作效率
- 获得 24/7 的智能支持

这个功能为用户提供了更强大的协作能力，是 AI 客服系统的重要组成部分。
