# 修复数字员工回复功能

## 问题描述

用户 @数字员工（如 `@天气助手 成都的天气怎么样`）时，数字员工没有正常回复。

## 问题原因

1. 数字员工的回复没有通过 WebSocket 广播给所有用户
2. 消息格式不统一，导致无法正确识别数字员工消息

## 解决方案

### 1. 修改前端发送逻辑（user_frontend/src/pages/Dashboard.jsx）

**改进点：**
- 检测 @数字员工后，调用 AI API 获取回复
- 将数字员工的回复通过 WebSocket 发送（格式：`[AI-员工名] 回复内容`）
- 添加"正在思考..."加载提示
- 延迟发送，确保用户消息先显示

**代码：**
```javascript
const sendMessage = async () => {
  if (!inputValue.trim() || !ws) return;
  
  const currentMessage = inputValue;
  
  // 发送用户消息
  ws.send(currentMessage);
  setInputValue('');
  
  // 检测 @数字员工
  const mentionPattern = /@(\S+)/g;
  const mentions = [...currentMessage.matchAll(mentionPattern)];
  
  if (mentions.length > 0 && roomEmployees.length > 0) {
    for (const match of mentions) {
      const mentionedName = match[1];
      const employee = roomEmployees.find(emp => emp.name === mentionedName);
      
      if (employee) {
        message.loading(`${employee.name} 正在思考...`, 0);
        
        try {
          const response = await api.post(`/chatrooms/${activeRoom}/employee_reply`, {
            employee_id: employee.id,
            message: currentMessage,
            user_name: user?.username
          });
          
          message.destroy();
          
          if (response.data.success && response.data.reply) {
            // 通过 WebSocket 发送数字员工的回复
            const employeeReply = `[AI-${employee.name}] @${user?.username} ${response.data.reply}`;
            
            setTimeout(() => {
              if (ws && ws.readyState === WebSocket.OPEN) {
                ws.send(employeeReply);
              }
            }, 800);
          }
        } catch (e) {
          message.destroy();
          console.error('数字员工回复失败:', e);
          message.error(e.response?.data?.detail || '数字员工回复失败');
        }
      }
    }
  }
};
```

### 2. 修改后端 WebSocket 处理（backend/main.py）

**改进点：**
- 识别数字员工消息格式（`[AI-员工名] 内容`）
- 使用负数 sender_id 标识数字员工
- 正确保存数字员工消息到数据库
- 广播时添加 `is_employee` 标记

**代码：**
```python
@app.websocket("/ws/chat/{room_id}/{user_id}")
async def websocket_endpoint(websocket: WebSocket, room_id: int, user_id: int, db: Session = Depends(get_db)):
    await manager.connect(websocket, room_id)
    try:
        while True:
            data = await websocket.receive_text()
            
            # 检查是否是数字员工的消息
            is_employee_message = data.startswith("[AI-")
            sender_name = "Unknown"
            actual_sender_id = user_id
            
            if is_employee_message:
                # 解析: [AI-员工名] 消息内容
                import re
                match = re.match(r'\[AI-(.+?)\]\s*(.*)', data)
                if match:
                    employee_name = match.group(1)
                    actual_content = match.group(2)
                    
                    employee = db.query(models.DigitalEmployee).filter(
                        models.DigitalEmployee.name == employee_name
                    ).first()
                    
                    if employee:
                        actual_sender_id = -employee.id  # 负数表示数字员工
                        sender_name = employee.name
                        data = actual_content
            else:
                user = db.query(models.User).filter(models.User.id == user_id).first()
                sender_name = user.username if user else "Unknown"
            
            # 保存消息
            new_msg = models.Message(room_id=room_id, sender_id=actual_sender_id, content=data)
            db.add(new_msg)
            db.commit()
            db.refresh(new_msg)
            
            # 广播消息
            msg_payload = {
                "id": new_msg.id,
                "room_id": room_id,
                "sender_id": actual_sender_id,
                "sender_name": sender_name,
                "content": data,
                "timestamp": new_msg.timestamp.isoformat(),
                "is_sensitive": False,
                "is_employee": actual_sender_id < 0
            }
            await manager.broadcast_to_room(msg_payload, room_id)
            
    except WebSocketDisconnect:
        manager.disconnect(websocket, room_id)
```

### 3. 修改数字员工回复 API（backend/api/chatrooms.py）

**改进点：**
- 不在 API 中保存消息（由 WebSocket 处理）
- 只返回 AI 生成的回复内容
- 添加详细的错误信息

**代码：**
```python
if response.status_code == 200:
    result = response.json()
    if "choices" in result and len(result["choices"]) > 0:
        reply = result["choices"][0]["message"]["content"]
        
        # 不保存到数据库，让 WebSocket 处理
        return {
            "success": True,
            "message": "Reply generated",
            "reply": reply,
            "employee_name": employee.name,
            "employee_id": employee.id
        }
    else:
        raise HTTPException(status_code=500, detail="Invalid AI response")
else:
    error_text = response.text
    raise HTTPException(status_code=500, detail=f"AI API error: {response.status_code} - {error_text}")
```

## 测试步骤

### 1. 确保后端服务运行

```bash
cd backend
python main.py
```

### 2. 确保前端服务运行

```bash
cd user_frontend
npm run dev
```

### 3. 测试数字员工回复

1. 登录用户前端
2. 进入包含数字员工的群组
3. 发送消息：`@天气助手 成都的天气怎么样`
4. 观察：
   - 应显示"天气助手 正在思考..."提示
   - 约 1-3 秒后，数字员工应回复
   - 数字员工的回复应显示橙黄色背景和 AI 徽章

### 4. 检查浏览器控制台

打开浏览器开发者工具（F12），查看：
- Network -> WS：WebSocket 连接状态
- Console：是否有错误信息

### 5. 检查后端日志

查看后端控制台输出，确认：
- AI API 调用是否成功
- WebSocket 消息是否正确处理

## 常见问题排查

### 问题 1：数字员工不回复

**检查清单：**
- [ ] AI 模型是否配置正确（管理后台 -> 大模型管理）
- [ ] API Key 是否有效
- [ ] Base URL 是否正确
- [ ] 数字员工是否已添加到群组
- [ ] 网络连接是否正常

**调试方法：**
```javascript
// 在浏览器控制台查看错误
console.log('Room Employees:', roomEmployees);
console.log('Mentioned Name:', mentionedName);
console.log('Found Employee:', employee);
```

### 问题 2：回复显示但样式不对

**检查：**
- [ ] CSS 文件是否正确加载
- [ ] `is_employee` 字段是否正确设置
- [ ] 消息的 `sender_id` 是否为负数

**解决：**
- 清除浏览器缓存
- 强制刷新（Ctrl+F5）

### 问题 3：AI API 调用失败

**错误信息示例：**
```
AI API error: 401 - Unauthorized
```

**解决：**
1. 检查 API Key 是否正确
2. 检查 API Key 是否有足够的配额
3. 检查 Base URL 是否正确

### 问题 4：WebSocket 连接断开

**症状：**
- 消息发送后没有反应
- 控制台显示 WebSocket 错误

**解决：**
1. 刷新页面重新连接
2. 检查后端服务是否运行
3. 检查防火墙设置

## 消息流程

```
用户输入: @天气助手 成都的天气怎么样
    ↓
前端检测到 @数字员工
    ↓
通过 WebSocket 发送用户消息
    ↓
调用 /chatrooms/{room_id}/employee_reply API
    ↓
后端调用 AI 模型 API
    ↓
AI 返回回复内容
    ↓
前端收到回复，构造消息: [AI-天气助手] @用户 回复内容
    ↓
通过 WebSocket 发送数字员工消息
    ↓
后端 WebSocket 识别 [AI-] 前缀
    ↓
解析员工名称，查找数字员工
    ↓
使用负数 sender_id 保存消息
    ↓
广播给所有在线用户（包含 is_employee: true）
    ↓
前端接收消息，显示橙黄色样式
```

## 性能优化建议

### 1. 添加缓存

对于常见问题，可以缓存 AI 的回复：

```python
# 使用 Redis 或内存缓存
cache_key = f"ai_reply:{employee_id}:{hash(message)}"
cached_reply = cache.get(cache_key)
if cached_reply:
    return cached_reply
```

### 2. 异步处理

对于复杂的 AI 调用，可以使用异步任务队列：

```python
# 使用 Celery 或 RQ
task = generate_ai_reply.delay(employee_id, message)
```

### 3. 超时处理

设置合理的超时时间，避免用户等待过久：

```python
async with httpx.AsyncClient(timeout=10.0) as client:
    # 10 秒超时
```

## 安全考虑

### 1. 速率限制

防止用户频繁调用 AI API：

```python
from fastapi_limiter import FastAPILimiter
from fastapi_limiter.depends import RateLimiter

@router.post("/{room_id}/employee_reply", dependencies=[Depends(RateLimiter(times=10, seconds=60))])
```

### 2. 内容过滤

过滤敏感内容：

```python
def filter_sensitive_content(content: str) -> str:
    # 实现内容过滤逻辑
    return filtered_content
```

### 3. 权限验证

确保只有群成员可以触发数字员工：

```python
# 已在代码中实现
membership = db.query(models.RoomMember).filter(
    models.RoomMember.room_id == room_id,
    models.RoomMember.user_id == current_user.id
).first()

if not membership:
    raise HTTPException(status_code=403, detail="Not a member of this room")
```

## 总结

修复后的功能特点：
- ✅ 数字员工能够正确回复
- ✅ 回复通过 WebSocket 实时显示
- ✅ 消息正确保存到数据库
- ✅ 显示特殊样式（橙黄色背景）
- ✅ 添加加载提示
- ✅ 错误处理完善

如果仍有问题，请检查：
1. 浏览器控制台错误
2. 后端日志输出
3. AI 模型配置
4. 网络连接状态
