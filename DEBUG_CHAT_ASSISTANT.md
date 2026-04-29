# 对话助手调试指南

## 问题：没有显示AI总结和图表

### 症状
- ✅ SQL查询执行成功
- ✅ 显示查询结果（返回X条记录）
- ❌ 没有显示AI的分析总结
- ❌ 没有显示图表

### 可能原因

1. **第二次模型调用失败**
   - API返回错误
   - 消息格式不正确
   - 模型不支持tool消息格式

2. **流式响应问题**
   - 响应被截断
   - 解析错误
   - 网络超时

3. **前端接收问题**
   - 事件处理错误
   - 状态更新失败

## 调试步骤

### 1. 查看后端日志

重启后端服务并观察日志：

```bash
cd backend
python main.py
```

**预期看到的日志**:
```
[DEBUG] SQL查询完成，查询结果: True, 记录数: 3
[DEBUG] 所有工具调用完成，消息历史长度: 4
[DEBUG] 消息历史:
  [0] role=system, has_content=True, has_tool_calls=False
  [1] role=user, has_content=True, has_tool_calls=False
  [2] role=assistant, has_content=False, has_tool_calls=True
  [3] role=tool, has_content=True, has_tool_calls=False
[DEBUG] 准备第二次调用模型，消息数: 4
[DEBUG] 发送第二次请求到模型...
[DEBUG] 开始接收流式响应...
[DEBUG] 流式响应完成，是否收到内容: True
```

**如果看到错误**:
```
[ERROR] 第二次请求失败: 400
```
说明模型调用失败，需要检查消息格式。

### 2. 检查消息格式

如果第二次调用失败，可能是消息格式问题。某些模型不支持 `role: "tool"` 的消息。

**解决方案**: 将tool消息转换为user消息

在 `backend/api/chat_assistant.py` 中，找到第二次调用前的位置，添加：

```python
# 转换tool消息为user消息（如果模型不支持tool格式）
converted_messages = []
for msg in messages:
    if msg.get("role") == "tool":
        # 将tool消息转换为user消息
        converted_messages.append({
            "role": "user",
            "content": f"工具执行结果：\n{msg['content']}"
        })
    else:
        converted_messages.append(msg)

payload["messages"] = converted_messages
```

### 3. 检查模型配置

确保模型支持：
- Function Calling
- 流式输出
- tool消息格式（或使用上面的转换方案）

**测试模型**:
```bash
cd backend
python test_chat_assistant.py
```

### 4. 检查前端接收

打开浏览器开发者工具 → Network → 找到 `/api/chat-assistant/chat` 请求

**检查响应内容**:
```
data: {"type":"tool_call",...}
data: {"type":"tool_result",...}
data: {"type":"content","content":"查询"}  ← 应该有这个
data: {"type":"content","content":"完成"}  ← 应该有这个
...
data: {"type":"done"}
```

如果只有前两个，没有 `type: 'content'`，说明第二次调用有问题。

### 5. 增加超时时间

如果查询结果很大，模型响应可能较慢。增加超时时间：

```python
stream_response = await client.post(
    ...,
    timeout=120.0  # 增加到120秒
)
```

## 快速修复方案

### 方案1: 简化消息格式（推荐）

如果模型不支持tool消息，使用简化格式：

```python
# 在第二次调用前
simple_messages = [
    {"role": "system", "content": system_prompt},
    {"role": "user", "content": user_message},
    {"role": "assistant", "content": f"我执行了SQL查询，结果如下：\n{json.dumps(query_result, ensure_ascii=False)}"},
    {"role": "user", "content": "请分析这些数据并生成总结"}
]

payload["messages"] = simple_messages
```

### 方案2: 使用非流式响应

如果流式响应有问题，改用非流式：

```python
payload["stream"] = False

response = await client.post(...)
result = response.json()
content = result["choices"][0]["message"]["content"]

# 模拟流式输出
for char in content:
    yield f"data: {json.dumps({'type': 'content', 'content': char})}\n\n"
    await asyncio.sleep(0.01)
```

### 方案3: 添加重试机制

```python
max_retries = 3
for attempt in range(max_retries):
    try:
        stream_response = await client.post(...)
        if stream_response.status_code == 200:
            break
    except Exception as e:
        if attempt == max_retries - 1:
            raise
        await asyncio.sleep(1)
```

## 测试清单

- [ ] 后端服务已重启
- [ ] 能看到完整的DEBUG日志
- [ ] 第二次模型调用成功（状态码200）
- [ ] 收到流式响应内容
- [ ] 前端能接收到 `type: 'content'` 的消息
- [ ] 能看到AI的分析总结
- [ ] 没有ERROR日志

## 常见错误及解决

### 错误1: 400 Bad Request
**原因**: 消息格式不正确
**解决**: 使用方案1简化消息格式

### 错误2: 超时
**原因**: 响应时间过长
**解决**: 增加timeout时间

### 错误3: 空响应
**原因**: 模型没有返回内容
**解决**: 检查系统提示词，确保要求模型生成总结

### 错误4: JSON解析错误
**原因**: 响应格式不正确
**解决**: 添加错误处理，打印原始响应

## 临时解决方案

如果以上方案都不行，可以暂时禁用图表功能，只保留SQL查询和AI总结：

```python
# 在工具定义中，暂时只使用sql_tool
payload = {
    "model": ai_model.name,
    "messages": messages,
    "tools": [sql_tool],  # 移除 chart_tool
    "tool_choice": "auto",
    "stream": False
}
```

## 下一步

1. 重启后端服务
2. 查看后端日志
3. 测试查询
4. 根据日志信息定位问题
5. 应用对应的修复方案

## 联系支持

如果问题仍未解决，请提供：
1. 完整的后端日志
2. 浏览器Network请求详情
3. 使用的AI模型信息
4. 查询内容

---

**更新时间**: 2024年
**状态**: 调试中
