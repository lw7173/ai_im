# 默认模型和AI生成系统提示词功能

## 功能概述

本次更新添加了两个新功能：
1. **默认模型设置**：在模型管理中可以设置默认模型
2. **AI生成系统提示词**：在创建数字员工时，可以根据员工名称自动生成系统提示词

## 一、默认模型功能

### 数据库变更

**文件**: `backend/models.py`
- 在 `AIModel` 类中添加了 `is_default` 字段（Boolean类型）

**迁移脚本**: `backend/migrate_add_default_model.py`
```bash
# 运行迁移
cd backend
python migrate_add_default_model.py
```

### 后端API

**文件**: `backend/api/ai_agents.py`

1. **设置默认模型**
   - 路由: `POST /api/ai-agents/models/{model_id}/set-default`
   - 权限: 需要管理员权限
   - 功能: 将指定模型设置为默认，自动取消其他模型的默认状态

2. **获取默认模型**
   - 路由: `GET /api/ai-agents/models/default/get`
   - 权限: 公开接口
   - 功能: 获取当前默认模型，如果没有则返回第一个模型

### 前端UI

**文件**: `admin_frontend/src/pages/AdminDashboard_new.jsx`

**模型卡片变化**：
- 默认模型显示 "⭐ 默认模型" 标签（黄色）
- 非默认模型显示 "设为默认" 按钮
- 点击按钮即可设置为默认模型

**使用场景**：
- AI生成系统提示词时，如果未指定模型，将使用默认模型
- 其他需要模型的功能可以优先使用默认模型

## 二、AI生成系统提示词功能

### 后端API

**文件**: `backend/api/ai_agents.py`

**生成系统提示词**
- 路由: `POST /api/ai-agents/employees/generate-prompt`
- 权限: 需要管理员权限
- 参数:
  ```json
  {
    "employee_name": "客服助手",
    "model_id": 1  // 可选，不提供则使用默认模型
  }
  ```
- 返回:
  ```json
  {
    "success": true,
    "system_prompt": "生成的系统提示词内容...",
    "model_name": "gpt-3.5-turbo"
  }
  ```

**生成逻辑**：
1. 根据员工名称推断职责和专业领域
2. 定义清晰的角色定位和工作范围
3. 说明专业能力和服务特点
4. 设定合适的沟通风格和语气
5. 包含必要的行为准则和限制
6. 长度控制在200-400字之间

### 前端UI

**文件**: `admin_frontend/src/pages/AdminDashboard_new.jsx`

**数字员工创建Modal变化**：
1. 系统提示词字段的标签右侧添加了 "AI 生成" 按钮
2. 按钮样式：紫色渐变背景，带星星图标
3. 点击按钮触发 `handleGenerateSystemPrompt` 函数

**使用流程**：
1. 输入员工名称（必填）
2. 选择使用的模型（可选，不选则使用默认模型）
3. 点击 "AI 生成" 按钮
4. 等待生成完成（按钮显示loading状态）
5. 生成的系统提示词自动填充到输入框
6. 可以手动修改生成的内容
7. 保存数字员工

**状态管理**：
- `generatingPrompt`: Boolean - 控制生成按钮的loading状态

## 使用示例

### 1. 设置默认模型

1. 进入后台管理 → 大模型管理
2. 找到想要设置为默认的模型卡片
3. 点击 "设为默认" 按钮
4. 该模型卡片显示 "⭐ 默认模型" 标签

### 2. AI生成系统提示词

1. 进入后台管理 → 数字员工管理
2. 点击 "创建新员工"
3. 输入员工名称，例如: "技术支持专家"
4. 选择使用的模型（或使用默认模型）
5. 点击系统提示词字段右上角的 "AI 生成" 按钮
6. 等待几秒，系统提示词自动生成并填充
7. 根据需要修改生成的内容
8. 选择可用工具
9. 点击 "创建" 保存

## 生成示例

**员工名称**: "客服助手"

**生成的系统提示词示例**:
```
你是一位专业的客服助手，致力于为用户提供高效、友好的服务支持。

你的主要职责包括：
1. 解答用户的产品使用问题和常见疑问
2. 处理用户的投诉和建议，提供合理的解决方案
3. 引导用户完成操作流程，确保良好的使用体验
4. 收集用户反馈，协助改进产品和服务质量

你的服务特点：
- 态度友好、耐心细致，始终保持专业和礼貌
- 快速响应，准确理解用户需求
- 提供清晰、易懂的解答和指导
- 遇到复杂问题时，及时转接人工客服

行为准则：
- 不提供超出职责范围的承诺
- 保护用户隐私和信息安全
- 遇到无法解决的问题，诚实告知并寻求帮助
- 使用简洁明了的语言，避免专业术语
```

## 注意事项

1. **默认模型**：
   - 同一时间只能有一个默认模型
   - 设置新的默认模型会自动取消之前的默认状态
   - 删除默认模型前建议先设置其他模型为默认

2. **AI生成系统提示词**：
   - 必须先输入员工名称才能生成
   - 生成的内容仅供参考，建议根据实际需求调整
   - 生成质量取决于所选模型的能力
   - 生成失败时会显示错误提示

3. **性能考虑**：
   - AI生成可能需要几秒钟时间
   - 建议在网络良好的环境下使用
   - 生成过程中按钮会显示loading状态

## 技术细节

### 前端状态管理
```javascript
const [generatingPrompt, setGeneratingPrompt] = useState(false);
```

### API调用
```javascript
const handleGenerateSystemPrompt = async () => {
  const employeeName = employeeForm.getFieldValue('name');
  const modelId = employeeForm.getFieldValue('model_id');
  
  setGeneratingPrompt(true);
  try {
    const response = await api.post('/ai-agents/employees/generate-prompt', {
      employee_name: employeeName,
      model_id: modelId
    });
    
    if (response.data.success) {
      employeeForm.setFieldsValue({
        system_prompt: response.data.system_prompt
      });
      message.success('系统提示词生成成功！');
    }
  } catch (e) {
    message.error(e.response?.data?.detail || '生成失败');
  } finally {
    setGeneratingPrompt(false);
  }
};
```

## 文件清单

### 后端文件
- `backend/models.py` - 添加 is_default 字段
- `backend/migrate_add_default_model.py` - 数据库迁移脚本
- `backend/api/ai_agents.py` - 添加API接口

### 前端文件
- `admin_frontend/src/pages/AdminDashboard_new.jsx` - UI和交互逻辑

## 测试建议

1. **默认模型功能测试**：
   - 创建多个模型
   - 设置不同模型为默认
   - 验证只有一个模型显示默认标签
   - 删除默认模型后验证行为

2. **AI生成系统提示词测试**：
   - 测试不同类型的员工名称（客服、技术、销售等）
   - 测试使用默认模型和指定模型
   - 测试未输入员工名称时的提示
   - 测试生成失败的错误处理
   - 验证生成的内容质量和相关性
