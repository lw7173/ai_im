# 工具调用记录功能快速测试

## 🎉 功能已完成

工具调用记录功能已经在后端完整实现！

## 🚀 快速测试（使用API）

### 1. 测试工具执行并记录

```bash
# 执行工具（会自动记录）
curl -X POST "http://localhost:8000/api/ai-agents/tools/1/execute" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "parameters": {"city": "北京"},
    "employee_id": 1,
    "user_id": 1,
    "room_id": 1
  }'
```

### 2. 查看调用记录

```bash
# 查看所有调用记录
curl "http://localhost:8000/api/ai-agents/tool-call-logs?limit=10" \
  -H "Authorization: Bearer YOUR_TOKEN"

# 查看指定工具的调用记录
curl "http://localhost:8000/api/ai-agents/tool-call-logs?tool_id=1" \
  -H "Authorization: Bearer YOUR_TOKEN"

# 查看指定数字员工的调用记录
curl "http://localhost:8000/api/ai-agents/tool-call-logs?employee_id=1" \
  -H "Authorization: Bearer YOUR_TOKEN"

# 查看失败的调用记录
curl "http://localhost:8000/api/ai-agents/tool-call-logs?status=error" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

### 3. 查看统计信息

```bash
# 查看所有工具的统计
curl "http://localhost:8000/api/ai-agents/tool-call-logs/stats" \
  -H "Authorization: Bearer YOUR_TOKEN"

# 查看指定工具的统计
curl "http://localhost:8000/api/ai-agents/tool-call-logs/stats?tool_id=1" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

## 📊 返回数据示例

### 调用记录列表
```json
[
  {
    "id": 1,
    "tool_id": 1,
    "tool_name": "weather_query",
    "employee_id": 1,
    "employee_name": "天气助手",
    "user_id": 1,
    "user_name": "admin",
    "room_id": 1,
    "room_name": "测试群组",
    "input_params": {"city": "北京"},
    "output_result": "北京今天晴，温度25°C",
    "status": "success",
    "error_message": null,
    "execution_time": 150,
    "timestamp": "2026-04-18T10:30:00"
  }
]
```

### 统计信息
```json
{
  "total_calls": 100,
  "success_calls": 95,
  "error_calls": 5,
  "success_rate": 95.0,
  "avg_execution_time": 145.5
}
```

## 🔍 记录的信息

每条调用记录包含：
- ✅ 工具ID和名称
- ✅ 数字员工ID和名称
- ✅ 用户ID和用户名
- ✅ 聊天室ID和名称
- ✅ 输入参数（JSON）
- ✅ 输出结果（文本）
- ✅ 执行状态（success/error）
- ✅ 错误信息（如果失败）
- ✅ 执行时间（毫秒）
- ✅ 调用时间戳

## 💡 使用场景

### 场景1：确认工具是否被调用
```bash
# 查看某个工具的最近10次调用
curl "http://localhost:8000/api/ai-agents/tool-call-logs?tool_id=1&limit=10" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

### 场景2：检查调用是否成功
```bash
# 查看失败的调用
curl "http://localhost:8000/api/ai-agents/tool-call-logs?status=error" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

### 场景3：分析工具性能
```bash
# 查看统计信息
curl "http://localhost:8000/api/ai-agents/tool-call-logs/stats?tool_id=1" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

### 场景4：追踪数字员工行为
```bash
# 查看某个数字员工的所有工具调用
curl "http://localhost:8000/api/ai-agents/tool-call-logs?employee_id=1" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

## 🎯 前端集成建议

### 在工具管理页面添加按钮
```jsx
<button onClick={() => viewToolLogs(tool.id)}>
  查看调用记录
</button>
```

### 显示统计信息
```jsx
<div className="tool-stats">
  <span>总调用: {stats.total_calls}</span>
  <span>成功率: {stats.success_rate}%</span>
  <span>平均耗时: {stats.avg_execution_time}ms</span>
</div>
```

### 显示调用记录
```jsx
{logs.map(log => (
  <div key={log.id} className={`log-item ${log.status}`}>
    <div className="log-header">
      <span>{new Date(log.timestamp).toLocaleString()}</span>
      <span className={log.status}>{log.status}</span>
      <span>{log.execution_time}ms</span>
    </div>
    <div className="log-details">
      <div>员工: {log.employee_name}</div>
      <div>输入: {JSON.stringify(log.input_params)}</div>
      <div>输出: {log.output_result}</div>
    </div>
  </div>
))}
```

## 📝 API端点总结

| 方法 | 端点 | 功能 |
|------|------|------|
| GET | `/api/ai-agents/tool-call-logs` | 获取调用记录列表 |
| GET | `/api/ai-agents/tool-call-logs/stats` | 获取统计信息 |
| DELETE | `/api/ai-agents/tool-call-logs/{log_id}` | 删除单条记录 |
| DELETE | `/api/ai-agents/tool-call-logs` | 批量清空记录 |
| POST | `/api/ai-agents/tools/{tool_id}/execute` | 执行工具（自动记录） |

## ✅ 已实现的功能

- ✅ 数据库表和模型
- ✅ 数据库迁移脚本
- ✅ 查询调用记录API
- ✅ 统计信息API
- ✅ 删除记录API
- ✅ 工具执行时自动记录
- ✅ 记录执行时间
- ✅ 记录成功/失败状态
- ✅ 记录错误信息

## 🔜 待实现（前端）

- [ ] 调用记录Modal界面
- [ ] 统计图表展示
- [ ] 过滤和搜索功能
- [ ] 导出功能

## 📚 详细文档

查看 `TOOL_CALL_LOGS_IMPLEMENTATION.md` 获取完整实现文档。

---

**现在可以通过API查看工具调用记录了！** 🎉
