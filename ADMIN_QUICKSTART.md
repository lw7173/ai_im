# 管理后台快速启动指南

## 概述

本指南将帮助你快速启动和使用管理后台的所有功能。

## 前置条件

- Python 3.8+
- Node.js 16+
- npm 或 yarn

## 快速启动

### 1. 启动后端服务

```bash
# 进入后端目录
cd backend

# 安装依赖（如果还没安装）
pip install -r requirements.txt

# 启动后端服务
python main.py
```

后端服务将在 `http://localhost:8000` 启动

### 2. 启动前端服务

```bash
# 进入管理前端目录
cd admin_frontend

# 安装依赖（如果还没安装）
npm install

# 启动开发服务器
npm run dev
```

前端服务将在 `http://localhost:5173` 启动

### 3. 创建管理员账号

如果是首次使用，需要先创建管理员账号：

```bash
cd backend
python create_test_users.py
```

这将创建以下账号：
- 管理员: `admin` / `admin123`
- 测试用户: `user1` / `password123`

### 4. 登录管理后台

1. 打开浏览器访问 `http://localhost:5173`
2. 使用管理员账号登录：
   - 用户名: `admin`
   - 密码: `admin123`

## 功能使用指南

### 用户管理

1. 点击左侧菜单"用户管理"
2. 点击"添加新用户"创建新用户
3. 填写用户信息：
   - 用户名
   - 邮箱
   - 密码
4. 点击"创建用户"完成

**操作示例：**
- 查看用户详情：点击眼睛图标
- 禁用/启用用户：点击禁止图标
- 删除用户：点击垃圾桶图标

### 聊天信息管理

1. 点击左侧菜单"聊天信息"
2. 查看所有聊天记录
3. 点击"AI 分析"按钮进行敏感信息检测
4. 右侧面板显示实时统计：
   - 今日消息数
   - 敏感消息数
   - 活跃用户数

### 大模型管理

1. 点击左侧菜单"大模型管理"
2. 点击"添加新模型"
3. 填写模型配置：
   ```
   模型名称: gpt-4
   API Key: sk-your-api-key
   Base URL: https://api.openai.com/v1
   ```
4. 点击"创建"完成

**支持的模型：**
- OpenAI GPT-3.5/GPT-4
- Anthropic Claude
- Google Gemini
- 其他兼容 OpenAI API 的模型

### 工具管理

1. 点击左侧菜单"工具管理"
2. 点击"添加新工具"
3. 填写工具信息：
   - 工具名称: 天气查询
   - 工具描述: 查询指定城市的天气信息
   - 参数 Schema:
   ```json
   {
     "type": "object",
     "properties": {
       "city": {
         "type": "string",
         "description": "城市名称"
       }
     },
     "required": ["city"]
   }
   ```
4. 点击"创建"完成

### 数字员工管理

1. 点击左侧菜单"数字员工管理"
2. 点击"创建新员工"
3. 填写员工配置：
   - 员工名称: 客服助手
   - 使用模型: 选择已配置的模型
   - 系统提示词: 
   ```
   你是一个专业的客服助手，负责回答用户问题。
   你应该友好、耐心、专业地为用户提供帮助。
   ```
   - 可用工具: 选择员工可以使用的工具
4. 点击"创建"完成

### 数据分析中心

1. 点击左侧菜单"数据分析"
2. 查看统计卡片：
   - 总用户数
   - 活跃用户数
   - 消息总量
   - AI 模型数
3. 查看趋势图：
   - 每小时消息量变化
   - 消息风险分布

## 测试功能

运行测试脚本验证所有功能：

```bash
cd backend
python test_admin_features.py
```

测试脚本将自动测试：
- ✓ 用户管理功能
- ✓ 聊天记录管理
- ✓ 大模型管理
- ✓ 工具管理
- ✓ 数字员工管理
- ✓ 数据分析功能

## 常见问题

### 1. 无法登录

**问题：** 提示用户名或密码错误

**解决：**
```bash
cd backend
python reset_password.py
```

### 2. 后端连接失败

**问题：** 前端无法连接到后端

**解决：**
1. 确认后端服务已启动
2. 检查后端地址配置：`admin_frontend/src/services/api.js`
3. 确认 CORS 配置正确

### 3. 创建模型失败

**问题：** 提示创建模型失败

**解决：**
1. 确认 API Key 格式正确
2. 确认 Base URL 格式正确（需要包含协议 https://）
3. 检查后端日志查看详细错误

### 4. 工具参数 Schema 错误

**问题：** 提示 JSON 格式错误

**解决：**
1. 使用 JSON 验证工具检查格式
2. 确保所有引号使用双引号
3. 确保没有多余的逗号

### 5. 数字员工创建失败

**问题：** 提示创建失败

**解决：**
1. 确认已创建至少一个模型
2. 确认模型 ID 存在
3. 检查系统提示词不为空

## API 文档

访问 `http://localhost:8000/docs` 查看完整的 API 文档（Swagger UI）

## 目录结构

```
admin_frontend/
├── src/
│   ├── pages/
│   │   ├── Login.jsx              # 登录页面
│   │   ├── AdminDashboard.jsx     # 旧版管理后台
│   │   └── AdminDashboard_new.jsx # 新版管理后台（完整功能）
│   ├── components/                # 组件目录
│   ├── services/
│   │   └── api.js                 # API 配置
│   └── store/
│       └── authStore.js           # 认证状态管理
├── FEATURES.md                    # 功能说明文档
└── package.json

backend/
├── api/
│   ├── admin.py                   # 管理员 API
│   ├── ai_agents.py               # AI 代理 API
│   ├── users.py                   # 用户 API
│   └── chatrooms.py               # 聊天室 API
├── core/
│   ├── deps.py                    # 依赖注入
│   └── security.py                # 安全相关
├── models.py                      # 数据库模型
├── schemas.py                     # Pydantic 模型
├── database.py                    # 数据库配置
├── main.py                        # 主程序
├── test_admin_features.py         # 功能测试脚本
└── requirements.txt               # Python 依赖
```

## 下一步

1. 配置你的第一个 AI 模型
2. 创建一些工具
3. 创建数字员工并分配工具
4. 在用户前端测试聊天功能
5. 在管理后台监控和分析数据

## 技术支持

如需帮助，请查看：
- `admin_frontend/FEATURES.md` - 详细功能说明
- `http://localhost:8000/docs` - API 文档
- 项目 README.md

## 更新日志

### v1.0.0 (2024-01-XX)
- ✅ 完整的用户管理功能
- ✅ 聊天信息监控和 AI 分析
- ✅ 大模型配置管理
- ✅ 工具管理系统
- ✅ 数字员工管理
- ✅ 数据分析中心
- ✅ 实时统计和可视化
- ✅ 响应式设计
- ✅ 完整的 CRUD 操作

---

祝使用愉快！🎉
