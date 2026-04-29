# 图表不显示问题调试指南

## 当前状态

根据截图：
- ✅ SQL查询成功执行
- ✅ AI总结正常显示
- ❌ 图表没有显示

## 已完成的修复

### 1. 消息格式优化
- 简化消息历史，只保留SQL查询结果
- 避免AI在总结中输出工具调用信息

### 2. 添加详细调试日志
在以下位置添加了调试信息：
- 图表生成函数入口
- 数据验证
- 配置生成
- 错误处理

## 调试步骤

### 步骤1: 重启后端服务

**重要**: 必须重启后端才能应用最新修改

```bash
# 停止现有后端服务（Ctrl+C）
cd backend
python main.py
```

### 步骤2: 测试查询

在对话助手中输入：
```
统计每个用户的消息数量
```

### 步骤3: 查看后端日志

后端会输出详细的调试信息，请关注以下日志：

#### 正常流程日志
```
[DEBUG] SQL查询完成，查询结果: True, 记录数: 5
[DEBUG] 开始生成图表，数据行数: 5
[DEBUG] generate_chart_config 被调用: chart_type=bar, title=用户消息统计, data_len=5
[DEBUG] 数据列: ['sender_id', 'message_count']
[DEBUG] 第一行数据: {'sender_id': 1, 'message_count': 10}
[DEBUG] x_key=sender_id, y_keys=['message_count']
[DEBUG] 图表配置生成完成: type=bar, series_count=1
[DEBUG] 图表配置生成成功，配置大小: 456 字符
[DEBUG] 图表生成完成: True
```

#### 可能的错误日志

**错误1: 数据为空**
```
[ERROR] 数据为空，无法生成图表
[ERROR] 图表配置生成失败，generate_chart_config返回None
```
**原因**: SQL查询没有返回数据
**解决**: 检查数据库是否有数据

**错误2: 没有查询结果**
```
[ERROR] 无法生成图表: last_query_result为空
```
**原因**: SQL查询工具没有被调用或失败
**解决**: 检查AI模型是否正确调用了工具

**错误3: 数据格式问题**
```
[DEBUG] 数据列: ['date', 'count']
[DEBUG] 第一行数据: {'date': '2024-04-18', 'count': '10'}
[DEBUG] x_key=date, y_keys=[]
```
**原因**: 数值列被识别为字符串
**解决**: 需要修改SQL查询，使用CAST转换类型

### 步骤4: 查看浏览器控制台

按 F12 打开开发者工具：

#### Network 标签
1. 找到 `/api/chat-assistant/chat` 请求
2. 查看 Response 标签
3. 搜索 `chart_result`
4. 检查是否有 `"success": true` 和 `"config"` 字段

#### Console 标签
查看是否有以下错误：
- `echarts is not defined` - echarts库未加载
- `Cannot read property 'setOption'` - 图表组件错误
- 其他JavaScript错误

## 常见问题排查

### 问题1: 后端日志显示图表生成成功，但前端不显示

**排查步骤**:
1. 检查浏览器Network，确认收到了 `chart_result` 数据
2. 检查前端Console是否有错误
3. 检查 `echarts` 和 `echarts-for-react` 是否安装

**解决方法**:
```bash
cd admin_frontend
npm install echarts echarts-for-react
npm run dev
```

### 问题2: 后端日志显示"数据为空"

**排查步骤**:
1. 检查数据库是否有消息数据
2. 运行SQL查询验证

**验证方法**:
```bash
cd backend
python
>>> from database import SessionLocal
>>> from models import Message
>>> db = SessionLocal()
>>> messages = db.query(Message).all()
>>> print(f"消息数量: {len(messages)}")
```

### 问题3: AI没有调用图表工具

**可能原因**:
- AI模型认为数据不适合可视化
- 系统提示词不够明确

**解决方法**: 在查询中明确要求图表
```
统计每个用户的消息数量，并生成柱状图
```

### 问题4: 图表类型不合适

**当前支持的图表类型**:
- `bar` - 柱状图（适合对比）
- `line` - 折线图（适合趋势）
- `pie` - 饼图（适合占比）
- `scatter` - 散点图（适合分布）

**AI会根据数据特征自动选择**，但可以在查询中指定：
```
统计每个用户的消息数量，用饼图显示
```

## 测试用例

### 测试用例1: 柱状图
```
查询: 统计每个用户的消息数量
预期SQL: SELECT sender_id, COUNT(*) as message_count FROM messages GROUP BY sender_id
预期图表: 柱状图，x轴为用户ID，y轴为消息数量
```

### 测试用例2: 折线图
```
查询: 显示最近10天每天的消息数量趋势
预期SQL: SELECT DATE(timestamp) as date, COUNT(*) as count FROM messages WHERE timestamp >= datetime('now', '-10 days') GROUP BY date ORDER BY date
预期图表: 折线图，x轴为日期，y轴为消息数量
```

### 测试用例3: 饼图
```
查询: 统计不同消息类型的占比
预期SQL: SELECT message_type, COUNT(*) as count FROM messages GROUP BY message_type
预期图表: 饼图，显示各类型消息的占比
```

## 手动测试图表生成

如果需要单独测试图表生成功能：

```python
# backend/test_chart_generation.py
from api.chat_assistant import generate_chart_config

# 测试数据
test_data = [
    {"sender_id": 1, "message_count": 10},
    {"sender_id": 2, "message_count": 15},
    {"sender_id": 3, "message_count": 8},
]

# 生成柱状图配置
config = generate_chart_config(test_data, "bar", "用户消息统计")
print("图表配置:", config)

# 验证配置
assert config is not None, "配置不应为空"
assert "series" in config, "应包含series"
assert len(config["series"]) > 0, "series不应为空"
print("✅ 图表配置生成成功")
```

运行测试：
```bash
cd backend
python test_chart_generation.py
```

## 下一步

完成上述调试步骤后，请提供：

1. **后端日志** - 包含所有 [DEBUG] 和 [ERROR] 信息
2. **浏览器Network截图** - 显示 chart_result 的响应内容
3. **浏览器Console截图** - 显示是否有JavaScript错误
4. **测试查询** - 您输入的具体查询内容

这些信息将帮助我们精确定位问题所在。

## 预期结果

修复成功后，您应该看到：

1. **SQL查询卡片** - 显示查询语句和结果数量
2. **图表** - 根据数据类型自动生成的可视化图表
3. **AI总结** - 对数据的友好解读和洞察

图表应该：
- ✅ 正确渲染
- ✅ 数据准确
- ✅ 支持交互（鼠标悬停显示数值）
- ✅ 样式美观

## 联系支持

如果问题仍未解决，请提供完整的调试信息，我会进一步协助排查。
