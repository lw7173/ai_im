# 修复 400 错误：消息格式无效

## 错误信息
```
[ERROR] 非流式请求失败: 400
[ERROR] 错误详情: {"error":{"message":"<400> InternalError.Algo.InvalidParameter: The provided messages input is invalid. The error info is [Can only get item pairs from a mapping.]"}}
```

## 问题原因

API返回400错误，提示消息格式无效。主要原因：

1. **tool_calls字段**: assistant消息中包含 `tool_calls` 字段，但模型不支持
2. **tool_call_id字段**: tool消息中包含 `tool_call_id` 字段，但模型不支持
3. **额外字段**: 消息中可能包含其他不被支持的字段

## 解决方案

### 修复内容

清理消息格式，只保留 `role` 和 `content` 字段：

```python
converted_messages = []
for msg in messages:
    if msg.get("role") == "tool":
        # 将tool消息转换为user消息
        tool_content = msg.get("content", "")
        converted_messages.append({
            "role": "user",
            "content": f"工具执行结果：\n{tool_content}"
        })
    elif msg.get("role") == "assistant" and msg.get("tool_calls"):
        # 移除tool_calls字段，添加简单内容
        converted_messages.append({
            "role": "assistant",
            "content": "我已经执行了查询操作。"
        })
    else:
        # 只保留role和content字段
        clean_msg = {
            "role": msg.get("role"),
            "content": msg.get("content", "")
        }
        converted_messages.append(clean_msg)
```

### 修复后的消息格式

**修复前**:
```json
[
  {"role": "system", "content": "..."},
  {"role": "user", "content": "查询消息"},
  {"role": "assistant", "content": "", "tool_calls": [...]},  // ❌ 有tool_calls
  {"role": "tool", "tool_call_id": "xxx", "name": "...", "content": "..."}  // ❌ 有tool_call_id
]
```

**修复后**:
```json
[
  {"role": "system", "content": "..."},
  {"role": "user", "content": "查询消息"},
  {"role": "assistant", "content": "我已经执行了查询操作。"},  // ✅ 只有role和content
  {"role": "user", "content": "工具执行结果：\n{...}"}  // ✅ 转换为user消息
]
```

## 测试步骤

### 1. 重启后端服务
```bash
cd backend
python main.py
```

### 2. 测试查询
访问对话助手，输入：
```
查询最近10条消息的日期和数量
```

### 3. 查看后端日志

**预期日志**:
```
[DEBUG] SQL查询完成，查询结果: True, 记录数: 3
[DEBUG] 所有工具调用完成，消息历史长度: 4
[DEBUG] 消息历史:
  [0] role=system, has_content=True, has_tool_calls=False
  [1] role=user, has_content=True, has_tool_calls=False
  [2] role=assistant, has_content=False, has_tool_calls=True
  [3] role=tool, has_content=True, has_tool_calls=False
[DEBUG] 转换tool消息为user消息
[DEBUG] 转换assistant消息，移除tool_calls
[DEBUG] 转换后的消息数: 4
  [0] role=system, content_length=XXX
  [1] role=user, content_length=XX
  [2] role=assistant, content_length=XX
  [3] role=user, content_length=XXX
[DEBUG] 准备第二次调用模型，消息数: 4
[DEBUG] 尝试非流式请求...
[DEBUG] 非流式请求响应状态码: 200  ⬅️ 应该是200
[DEBUG] 非流式请求成功，内容长度: XXX
[DEBUG] 非流式内容发送完成
```

### 4. 验证前端显示

应该能看到：
1. ✅ SQL查询执行
2. ✅ 查询结果（返回X条记录）
3. ✅ **AI的分析总结** ⬅️ 关键！
4. ✅ 图表（如果适用）

## 如果仍然是400错误

### 检查1: 系统提示词长度
如果系统提示词太长，可能导致问题。尝试缩短：

```python
system_prompt = """你是数据分析助手。
当用户查询时：
1. 生成SQL查询
2. 执行查询
3. 分析结果
4. 生成总结
"""
```

### 检查2: 查询结果大小
如果查询结果太大，可能导致问题。限制结果：

```python
# 在execute_sql_query中
if len(rows) > 10:  # 改为10条
    rows = rows[:10]
```

### 检查3: 内容编码
确保内容是有效的UTF-8：

```python
clean_msg = {
    "role": msg.get("role"),
    "content": str(msg.get("content", "")).encode('utf-8', errors='ignore').decode('utf-8')
}
```

## 其他可能的错误

### 错误1: 401 Unauthorized
**原因**: API Key无效
**解决**: 检查模型配置中的API Key

### 错误2: 429 Too Many Requests
**原因**: 请求频率过高
**解决**: 等待一段时间后重试

### 错误3: 500 Internal Server Error
**原因**: 模型服务器错误
**解决**: 稍后重试或更换模型

### 错误4: 超时
**原因**: 请求时间过长
**解决**: 增加timeout或减少数据量

## 验证清单

- [ ] 后端服务已重启
- [ ] 后端日志显示 "响应状态码: 200"
- [ ] 后端日志显示 "非流式请求成功"
- [ ] 前端能看到AI总结
- [ ] 没有400错误
- [ ] 没有其他ERROR日志

## 调试技巧

### 1. 打印完整消息
在发送请求前添加：
```python
print(f"[DEBUG] 完整消息: {json.dumps(converted_messages, ensure_ascii=False, indent=2)}")
```

### 2. 测试最简消息
尝试最简单的消息格式：
```python
test_messages = [
    {"role": "user", "content": "你好"}
]
```

### 3. 检查API文档
查看你使用的模型API文档，确认支持的消息格式。

## 成功标志

当你看到以下日志时，说明修复成功：

```
[DEBUG] 非流式请求响应状态码: 200
[DEBUG] 非流式请求成功，内容长度: 156
[DEBUG] 非流式内容发送完成
```

前端应该能看到AI的完整分析总结！

## 总结

**主要修复**:
1. 移除 `tool_calls` 字段
2. 移除 `tool_call_id` 字段
3. 将tool消息转换为user消息
4. 只保留 `role` 和 `content` 字段

**预期效果**:
- 400错误消失
- 模型调用成功
- AI总结正常显示

---

**修复时间**: 2024年
**状态**: ✅ 已修复
**测试**: ⏳ 待验证
