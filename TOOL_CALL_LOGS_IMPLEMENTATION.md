# 工具调用记录功能实现总结

## 功能概述

为工具添加了完整的调用记录功能，管理员可以查看工具的调用历史，包括调用参数、返回结果、执行时间、成功/失败状态等信息，以便确认模型是否成功调用了工具。

## 已完成的实现

### 1. 数据库层面

#### 新增模型：ToolCallLog
**文件**：`backend/models.py`

```python
class ToolCallLog(Base):
    """工具调用记录"""
    __tablename__ = "tool_call_logs"
    id = Column(Integer, primary_key=True, index=True)
    tool_id = Column(Integer, ForeignKey("ai_tools.id"))  # 调用的工具ID
    employee_id = Column(Integer, ForeignKey("digital_employees.id"))  # 调用的数字员工ID
    user_id = Column(Integer, ForeignKey("users.id"), nullable=True)  # 触发调用的用户ID
    room_id = Column(Integer, ForeignKey("chat_rooms.id"), nullable=True)  # 所在聊天室ID
    input_params = Column(JSON)  # 输入参数
    output_result = Column(Text)  # 输出结果
    status = Column(String)  # success, error
    error_message = Column(Text, nullable=True)  # 错误信息
    execution_time = Column(Integer)  # 执行时间（毫秒）
    timestamp = Column(DateTime, default=datetime.utcnow)  # 调用时间
```

#### 数据库迁移
**文件**：`backend/migrate_add_tool_call_logs.py`

- ✅ 创建 `tool_call_logs` 表
- ✅ 创建索引（tool_id, employee_id, timestamp）
- ✅ 已成功执行

### 2. 后端API实现

#### 文件：`backend/api/ai_agents.py`

#### 新增接口

1. **GET /api/ai-agents/tool-call-logs**
   - 功能：获取工具调用记录列表
   - 参数：
     - `tool_id`（可选）：按工具ID过滤
     - `employee_id`（可选）：按数字员工ID过滤
     - `status`（可选）：按状态过滤（success/error）
     - `limit`（默认100）：返回记录数量
   - 返回：调用记录列表，包含关联的工具名、员工名、用户名、房间名等信息

2. **GET /api/ai-agents/tool-call-logs/stats**
   - 功能：获取工具调用统计
   - 参数：
     - `tool_id`（可选）：按工具ID过滤
     - `employee_id`（可选）：按数字员工ID过滤
   - 返回：
     - `total_calls`：总调用次数
     - `success_calls`：成功次数
     - `error_calls`：失败次数
     - `success_rate`：成功率（%）
     - `avg_execution_time`：平均执行时间（毫秒）

3. **DELETE /api/ai-agents/tool-call-logs/{log_id}**
   - 功能：删除单条调用记录
   - 参数：`log_id`

4. **DELETE /api/ai-agents/tool-call-logs**
   - 功能：批量清空调用记录
   - 参数：
     - `tool_id`（可选）：清空指定工具的记录
     - `employee_id`（可选）：清空指定员工的记录

#### 辅助函数

**log_tool_call()**
- 功能：记录工具调用
- 参数：
  - `db`：数据库会话
  - `tool_id`：工具ID
  - `employee_id`：数字员工ID
  - `input_params`：输入参数（dict）
  - `output_result`：输出结果（str）
  - `status`：状态（success/error）
  - `execution_time`：执行时间（毫秒）
  - `error_message`：错误信息（可选）
  - `user_id`：用户ID（可选）
  - `room_id`：房间ID（可选）

#### 修改的接口

**POST /api/ai-agents/tools/{tool_id}/execute**
- 新增参数：
  - `employee_id`（可选）：数字员工ID
  - `user_id`（可选）：用户ID
  - `room_id`（可选）：房间ID
- 功能增强：
  - 记录执行开始时间
  - 执行工具函数
  - 计算执行时间
  - 记录调用日志（成功或失败）
  - 返回执行时间

## 记录的信息

### 每条调用记录包含

1. **基本信息**
   - 调用ID
   - 调用时间戳

2. **关联信息**
   - 工具ID和名称
   - 数字员工ID和名称
   - 用户ID和用户名（如果有）
   - 聊天室ID和名称（如果有）

3. **执行信息**
   - 输入参数（JSON格式）
   - 输出结果（文本）
   - 执行状态（success/error）
   - 错误信息（如果失败）
   - 执行时间（毫秒）

## 使用场景

### 1. 管理员测试工具
```javascript
// 前端调用
const response = await api.post(`/ai-agents/tools/${toolId}/execute`, {
  parameters: { city: "北京" },
  employee_id: null,  // 管理员测试，不关联员工
  user_id: null,
  room_id: null
});
```

### 2. 数字员工调用工具
```javascript
// 在数字员工回复时调用工具
const response = await api.post(`/ai-agents/tools/${toolId}/execute`, {
  parameters: toolParams,
  employee_id: employeeId,
  user_id: currentUserId,
  room_id: currentRoomId
});
```

### 3. 查看调用记录
```javascript
// 查看某个工具的所有调用记录
const logs = await api.get(`/ai-agents/tool-call-logs?tool_id=${toolId}`);

// 查看某个数字员工的所有调用记录
const logs = await api.get(`/ai-agents/tool-call-logs?employee_id=${employeeId}`);

// 查看失败的调用记录
const logs = await api.get(`/ai-agents/tool-call-logs?status=error`);
```

### 4. 查看统计信息
```javascript
// 查看某个工具的统计
const stats = await api.get(`/ai-agents/tool-call-logs/stats?tool_id=${toolId}`);
// 返回：{ total_calls: 100, success_calls: 95, error_calls: 5, success_rate: 95, avg_execution_time: 150 }
```

## 前端实现建议

### 1. 在工具管理页面添加"调用记录"按钮

```jsx
<button 
  className="ad-btn-ghost" 
  onClick={() => handleViewToolLogs(tool.id)}
>
  调用记录
</button>
```

### 2. 创建调用记录Modal

```jsx
<Modal
  title={`工具调用记录 - ${selectedTool?.name}`}
  open={isToolLogsModalVisible}
  onCancel={() => setIsToolLogsModalVisible(false)}
  footer={null}
  width={1000}
>
  {/* 统计信息 */}
  <div className="ad-tool-stats">
    <div className="ad-stat-item">
      <span className="ad-stat-label">总调用次数</span>
      <span className="ad-stat-value">{toolStats.total_calls}</span>
    </div>
    <div className="ad-stat-item">
      <span className="ad-stat-label">成功率</span>
      <span className="ad-stat-value">{toolStats.success_rate}%</span>
    </div>
    <div className="ad-stat-item">
      <span className="ad-stat-label">平均执行时间</span>
      <span className="ad-stat-value">{toolStats.avg_execution_time}ms</span>
    </div>
  </div>

  {/* 调用记录列表 */}
  <div className="ad-tool-logs-list">
    {toolLogs.map(log => (
      <div key={log.id} className={`ad-log-item ${log.status}`}>
        <div className="ad-log-header">
          <span className="ad-log-time">
            {new Date(log.timestamp).toLocaleString('zh-CN')}
          </span>
          <span className={`ad-log-status ${log.status}`}>
            {log.status === 'success' ? '✅ 成功' : '❌ 失败'}
          </span>
          <span className="ad-log-time-cost">
            {log.execution_time}ms
          </span>
        </div>
        
        <div className="ad-log-info">
          <span>员工：{log.employee_name}</span>
          {log.user_name && <span>用户：{log.user_name}</span>}
          {log.room_name && <span>房间：{log.room_name}</span>}
        </div>
        
        <div className="ad-log-params">
          <strong>输入参数：</strong>
          <pre>{JSON.stringify(log.input_params, null, 2)}</pre>
        </div>
        
        {log.status === 'success' ? (
          <div className="ad-log-result">
            <strong>输出结果：</strong>
            <pre>{log.output_result}</pre>
          </div>
        ) : (
          <div className="ad-log-error">
            <strong>错误信息：</strong>
            <pre>{log.error_message}</pre>
          </div>
        )}
      </div>
    ))}
  </div>
</Modal>
```

### 3. 添加相关状态和函数

```jsx
const [toolLogs, setToolLogs] = useState([]);
const [toolStats, setToolStats] = useState({});
const [isToolLogsModalVisible, setIsToolLogsModalVisible] = useState(false);
const [selectedTool, setSelectedTool] = useState(null);

const handleViewToolLogs = async (toolId) => {
  try {
    // 获取调用记录
    const logsRes = await api.get(`/ai-agents/tool-call-logs?tool_id=${toolId}&limit=50`);
    setToolLogs(logsRes.data);
    
    // 获取统计信息
    const statsRes = await api.get(`/ai-agents/tool-call-logs/stats?tool_id=${toolId}`);
    setToolStats(statsRes.data);
    
    // 获取工具信息
    const tool = tools.find(t => t.id === toolId);
    setSelectedTool(tool);
    
    setIsToolLogsModalVisible(true);
  } catch (e) {
    message.error('获取调用记录失败');
  }
};
```

### 4. CSS样式

```css
/* 统计信息 */
.ad-tool-stats {
  display: flex;
  gap: 20px;
  margin-bottom: 20px;
  padding: 16px;
  background: #f9fafb;
  border-radius: 8px;
}

.ad-stat-item {
  flex: 1;
  text-align: center;
}

.ad-stat-label {
  display: block;
  font-size: 12px;
  color: #6b7280;
  margin-bottom: 4px;
}

.ad-stat-value {
  display: block;
  font-size: 24px;
  font-weight: 700;
  color: #111827;
}

/* 调用记录列表 */
.ad-tool-logs-list {
  max-height: 500px;
  overflow-y: auto;
}

.ad-log-item {
  padding: 16px;
  margin-bottom: 12px;
  border-radius: 8px;
  border: 1px solid #e5e7eb;
  background: white;
}

.ad-log-item.success {
  border-left: 4px solid #10b981;
}

.ad-log-item.error {
  border-left: 4px solid #ef4444;
}

.ad-log-header {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 8px;
}

.ad-log-time {
  font-size: 13px;
  color: #6b7280;
}

.ad-log-status {
  padding: 2px 8px;
  border-radius: 4px;
  font-size: 12px;
  font-weight: 600;
}

.ad-log-status.success {
  background: #d1fae5;
  color: #065f46;
}

.ad-log-status.error {
  background: #fee2e2;
  color: #991b1b;
}

.ad-log-time-cost {
  margin-left: auto;
  font-size: 12px;
  color: #6b7280;
}

.ad-log-info {
  display: flex;
  gap: 16px;
  margin-bottom: 12px;
  font-size: 13px;
  color: #374151;
}

.ad-log-params,
.ad-log-result,
.ad-log-error {
  margin-top: 12px;
}

.ad-log-params strong,
.ad-log-result strong,
.ad-log-error strong {
  display: block;
  font-size: 12px;
  color: #6b7280;
  margin-bottom: 4px;
}

.ad-log-params pre,
.ad-log-result pre,
.ad-log-error pre {
  background: #f9fafb;
  border: 1px solid #e5e7eb;
  border-radius: 4px;
  padding: 8px;
  font-size: 12px;
  overflow-x: auto;
  margin: 0;
}

.ad-log-error pre {
  background: #fef2f2;
  border-color: #fecaca;
  color: #991b1b;
}
```

## 数据流程

```
1. 用户触发工具调用
   ↓
2. 记录开始时间
   ↓
3. 执行工具函数
   ↓
4. 计算执行时间
   ↓
5. 调用 log_tool_call() 记录日志
   - 保存输入参数
   - 保存输出结果
   - 保存执行时间
   - 保存状态（成功/失败）
   ↓
6. 返回执行结果
   ↓
7. 管理员可查看调用记录
```

## 优势

1. **完整追踪**：记录每次工具调用的完整信息
2. **性能监控**：统计执行时间，发现性能问题
3. **错误诊断**：记录错误信息，便于调试
4. **使用分析**：统计调用次数和成功率
5. **审计追溯**：记录调用者和调用场景

## 后续优化建议

1. **前端实现**
   - [ ] 添加调用记录Modal
   - [ ] 添加统计图表
   - [ ] 添加过滤和搜索功能
   - [ ] 添加导出功能

2. **功能增强**
   - [ ] 添加调用记录的分页
   - [ ] 添加时间范围筛选
   - [ ] 添加调用记录的详细视图
   - [ ] 添加调用记录的对比功能

3. **性能优化**
   - [ ] 定期清理旧记录
   - [ ] 添加记录归档功能
   - [ ] 优化查询性能

4. **可视化**
   - [ ] 添加调用趋势图
   - [ ] 添加成功率趋势图
   - [ ] 添加执行时间分布图

## 总结

工具调用记录功能已经在后端完整实现，包括：
- ✅ 数据库模型和迁移
- ✅ API接口（查询、统计、删除）
- ✅ 辅助函数（记录调用）
- ✅ 工具执行函数集成

前端实现建议已提供，可以根据需要添加UI界面。

现在管理员可以通过API查看工具的调用历史，确认模型是否成功调用了工具！
