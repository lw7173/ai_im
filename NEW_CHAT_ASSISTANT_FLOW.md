# 对话助手新流程设计

## 设计理念

让AI更智能地决定：
1. **是否需要图表** - 不是所有查询都需要可视化
2. **图表类型和参数** - 根据实际数据选择最合适的图表

## 新流程

```
用户输入："统计每个用户的消息数量"
  ↓
【第一次AI调用】分析查询意图
  ├─ 生成SQL: SELECT sender_id, COUNT(*) as count FROM messages GROUP BY sender_id
  ├─ 判断需要图表: need_chart = true
  └─ 说明: 这是统计查询，适合可视化
  ↓
执行SQL查询
  ├─ 查询成功
  └─ 返回数据: [{sender_id: 1, count: 10}, ...]
  ↓
【第二次AI调用】生成图表参数（仅当need_chart=true）
  ├─ 分析数据特征
  ├─ 选择图表类型: bar（柱状图）
  ├─ 生成标题: "用户消息数量统计"
  └─ 说明: 柱状图适合对比不同用户的消息数量
  ↓
前端生成图表
  ├─ 使用ECharts渲染
  └─ 显示交互式图表
  ↓
【第三次AI调用】生成总结
  ├─ 分析查询结果
  ├─ 突出关键数据
  └─ 提供洞察
  ↓
完整展示
  ├─ SQL查询语句 ✅
  ├─ 图表（如需） ✅
  └─ 总结性结果 ✅
```

## 关键改进

### 1. 智能判断是否需要图表

**需要图表的场景**:
- ✅ 统计查询（COUNT, SUM, AVG）
- ✅ 分组对比（GROUP BY）
- ✅ 时间趋势（DATE, TIMESTAMP）
- ✅ 数据分布

**不需要图表的场景**:
- ❌ 查询单条记录
- ❌ 简单的列表查询
- ❌ 文本内容查询
- ❌ 查询失败或无数据

### 2. AI决定图表参数

**优势**:
- 根据实际数据选择图表类型
- 生成更准确的图表标题
- 提供图表解读说明

**示例**:
```json
{
  "chart_type": "bar",
  "title": "用户消息数量对比",
  "explanation": "柱状图清晰展示各用户的消息数量差异，便于对比"
}
```

### 3. 三次AI调用

| 调用 | 目的 | 输入 | 输出 |
|------|------|------|------|
| 第一次 | 生成SQL和判断 | 用户查询 | SQL + need_chart |
| 第二次 | 生成图表参数 | 查询结果 | chart_type + title |
| 第三次 | 生成总结 | 查询结果 | 友好的文字总结 |

## 工具定义

### execute_sql_query

```python
{
  "name": "execute_sql_query",
  "parameters": {
    "sql": "SELECT ...",           # SQL语句
    "explanation": "查询说明",      # 查询目的
    "need_chart": true/false       # 是否需要图表
  }
}
```

### generate_chart_params

```python
{
  "name": "generate_chart_params",
  "parameters": {
    "chart_type": "bar/line/pie/scatter",  # 图表类型
    "title": "图表标题",                    # 标题
    "explanation": "选择理由"               # 为什么选这个类型
  }
}
```

## 完整示例

### 示例1: 统计查询（需要图表）

**用户输入**: "统计每个用户的消息数量"

**第一次AI调用**:
```json
{
  "tool": "execute_sql_query",
  "args": {
    "sql": "SELECT sender_id, COUNT(*) as message_count FROM messages GROUP BY sender_id",
    "explanation": "统计每个用户发送的消息总数",
    "need_chart": true
  }
}
```

**SQL执行结果**:
```json
{
  "success": true,
  "count": 5,
  "data": [
    {"sender_id": 1, "message_count": 10},
    {"sender_id": 2, "message_count": 15},
    {"sender_id": 3, "message_count": 8}
  ]
}
```

**第二次AI调用**:
```json
{
  "tool": "generate_chart_params",
  "args": {
    "chart_type": "bar",
    "title": "用户消息数量统计",
    "explanation": "柱状图适合对比不同用户的消息数量"
  }
}
```

**前端显示**:
1. SQL查询卡片 ✅
2. 柱状图 ✅
3. AI总结："根据统计，共有5个用户发送了消息..." ✅

### 示例2: 简单查询（不需要图表）

**用户输入**: "查询ID为5的消息内容"

**第一次AI调用**:
```json
{
  "tool": "execute_sql_query",
  "args": {
    "sql": "SELECT * FROM messages WHERE id = 5",
    "explanation": "查询指定ID的消息详情",
    "need_chart": false
  }
}
```

**SQL执行结果**:
```json
{
  "success": true,
  "count": 1,
  "data": [
    {"id": 5, "content": "Hello", "sender_id": 1}
  ]
}
```

**前端显示**:
1. SQL查询卡片 ✅
2. 无图表（因为need_chart=false）
3. AI总结："查询到ID为5的消息..." ✅

### 示例3: 时间趋势（折线图）

**用户输入**: "显示最近7天的消息趋势"

**第一次AI调用**:
```json
{
  "tool": "execute_sql_query",
  "args": {
    "sql": "SELECT DATE(timestamp) as date, COUNT(*) as count FROM messages WHERE timestamp >= datetime('now', '-7 days') GROUP BY date ORDER BY date",
    "explanation": "统计最近7天每天的消息数量",
    "need_chart": true
  }
}
```

**第二次AI调用**:
```json
{
  "tool": "generate_chart_params",
  "args": {
    "chart_type": "line",
    "title": "最近7天消息量趋势",
    "explanation": "折线图清晰展示消息量随时间的变化趋势"
  }
}
```

**前端显示**:
1. SQL查询卡片 ✅
2. 折线图 ✅
3. AI总结："从趋势图可以看出..." ✅

## 技术实现

### 后端流程

```python
# 第一次调用：获取SQL和need_chart
response1 = ai_model.chat(
    messages=[user_query],
    tools=[sql_tool]
)

# 执行SQL
sql_result = execute_sql(response1.sql)

# 如果需要图表
if response1.need_chart and sql_result.success:
    # 第二次调用：生成图表参数
    response2 = ai_model.chat(
        messages=[sql_result],
        tools=[chart_params_tool]
    )
    
    # 生成图表配置
    chart_config = generate_chart_config(
        sql_result.data,
        response2.chart_type,
        response2.title
    )
    
    # 发送图表到前端
    yield chart_config

# 第三次调用：生成总结
response3 = ai_model.chat(
    messages=[sql_result],
    stream=True
)

# 流式输出总结
for chunk in response3:
    yield chunk
```

### 前端处理

```javascript
// 监听后端事件
eventSource.onmessage = (event) => {
  const data = JSON.parse(event.data);
  
  switch(data.type) {
    case 'tool_call':
      // 显示SQL查询卡片
      showSQLCard(data.sql, data.need_chart);
      break;
    
    case 'tool_result':
      // 显示查询结果状态
      showQueryResult(data.success, data.count);
      break;
    
    case 'chart_call':
      // 显示图表生成通知
      showChartNotice(data.chart_type, data.title);
      break;
    
    case 'chart_result':
      // 渲染图表
      if (data.success) {
        renderChart(data.config);
      }
      break;
    
    case 'content':
      // 流式显示AI总结
      appendContent(data.content);
      break;
  }
};
```

## 优势分析

### 1. 更智能
- ✅ AI决定是否需要图表
- ✅ AI选择最合适的图表类型
- ✅ 避免不必要的可视化

### 2. 更准确
- ✅ 基于实际数据选择图表
- ✅ 生成更准确的标题
- ✅ 提供图表解读

### 3. 更灵活
- ✅ 支持各种查询场景
- ✅ 简单查询不生成图表
- ✅ 复杂查询智能可视化

### 4. 更友好
- ✅ 完整的信息展示
- ✅ SQL + 图表 + 总结
- ✅ 清晰的数据洞察

## 性能考虑

### AI调用次数

**之前**: 2次
- 第一次：生成SQL + 调用工具
- 第二次：生成总结

**现在**: 2-3次
- 第一次：生成SQL + 判断need_chart
- 第二次：生成图表参数（仅当need_chart=true）
- 第三次：生成总结

**影响**: 
- 需要图表时：多1次调用（+2秒）
- 不需要图表时：相同（0秒）
- 平均增加：约1秒

### Token消耗

**需要图表的查询**:
- 第一次：~500 tokens
- 第二次：~200 tokens（图表参数）
- 第三次：~300 tokens（总结）
- **总计**: ~1000 tokens

**不需要图表的查询**:
- 第一次：~500 tokens
- 第二次：~300 tokens（总结）
- **总计**: ~800 tokens

## 测试用例

### 测试1: 统计查询
```
输入: "统计每个用户的消息数量"
预期: SQL + 柱状图 + 总结
```

### 测试2: 时间趋势
```
输入: "显示最近10天的消息趋势"
预期: SQL + 折线图 + 总结
```

### 测试3: 占比分布
```
输入: "统计不同消息类型的占比"
预期: SQL + 饼图 + 总结
```

### 测试4: 简单查询
```
输入: "查询ID为5的消息"
预期: SQL + 无图表 + 总结
```

### 测试5: 列表查询
```
输入: "查询最近10条消息"
预期: SQL + 无图表 + 总结
```

## 故障排查

### 问题1: 图表不生成

**检查**:
1. need_chart 是否为 true
2. SQL查询是否成功
3. 第二次AI调用是否成功

**日志**:
```
[DEBUG] SQL查询: SELECT ...
[DEBUG] 是否需要图表: true
[DEBUG] SQL查询成功，返回 5 条记录
[DEBUG] 需要生成图表，准备第二次调用AI
[DEBUG] AI生成图表参数: type=bar, title=...
```

### 问题2: 图表类型不合适

**原因**: AI选择的图表类型可能不是最优

**解决**: 
- 在查询中明确指定："用柱状图显示..."
- 或调整系统提示词

### 问题3: 响应时间长

**原因**: 多次AI调用增加了时间

**优化**:
- 使用更快的AI模型
- 缓存常见查询结果
- 并行处理部分步骤

## 总结

新流程的核心优势：
1. ✅ **智能判断** - AI决定是否需要图表
2. ✅ **精准选择** - 基于数据选择图表类型
3. ✅ **完整展示** - SQL + 图表 + 总结
4. ✅ **灵活适应** - 支持各种查询场景

---

**现在重启后端服务，测试新流程！** 🚀
