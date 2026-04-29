# 代码工具使用指南

## 概述

代码工具功能允许你为 AI 模型提供可执行的 Python 函数，让 AI 能够调用这些函数来完成特定任务。

## 功能特性

- ✅ 支持编写自定义 Python 函数
- ✅ 安全的沙箱执行环境
- ✅ 自动参数验证
- ✅ 一键测试功能
- ✅ 支持常用 Python 模块
- ✅ 详细的错误提示

## 快速开始

### 1. 创建代码工具

1. 进入管理后台 → 工具管理
2. 点击"添加新工具"
3. 勾选"这是一个代码工具"
4. 填写工具信息：
   - 工具名称
   - 工具描述
   - Python 函数代码
   - 参数 Schema

### 2. 编写函数代码

#### 简单示例：计算器

```python
def calculate(operation, a, b):
    """执行数学运算"""
    if operation == "add":
        return a + b
    elif operation == "subtract":
        return a - b
    elif operation == "multiply":
        return a * b
    elif operation == "divide":
        if b == 0:
            return "错误：除数不能为0"
        return a / b
    else:
        return "不支持的运算"
```

对应的参数 Schema：

```json
{
  "type": "object",
  "properties": {
    "operation": {
      "type": "string",
      "description": "运算类型",
      "enum": ["add", "subtract", "multiply", "divide"],
      "example": "add"
    },
    "a": {
      "type": "number",
      "description": "第一个数",
      "example": 10
    },
    "b": {
      "type": "number",
      "description": "第二个数",
      "example": 5
    }
  },
  "required": ["operation", "a", "b"]
}
```

#### 高级示例：日期格式化

```python
import datetime

def format_date(date_string, format_type):
    """格式化日期"""
    try:
        date_obj = datetime.datetime.strptime(date_string, "%Y-%m-%d")
        
        if format_type == "chinese":
            return date_obj.strftime("%Y年%m月%d日")
        elif format_type == "full":
            return date_obj.strftime("%Y-%m-%d %H:%M:%S")
        elif format_type == "short":
            return date_obj.strftime("%m/%d")
        else:
            return date_obj.strftime("%Y-%m-%d")
    except Exception as e:
        return f"日期解析错误: {str(e)}"
```

对应的参数 Schema：

```json
{
  "type": "object",
  "properties": {
    "date_string": {
      "type": "string",
      "description": "日期字符串 (格式: YYYY-MM-DD)",
      "example": "2024-01-15"
    },
    "format_type": {
      "type": "string",
      "description": "格式类型",
      "enum": ["chinese", "full", "short", "default"],
      "example": "chinese"
    }
  },
  "required": ["date_string", "format_type"]
}
```

### 3. 测试工具

创建工具后，点击"测试"按钮：
- 系统会自动使用 Schema 中的 `example` 值作为测试参数
- 显示函数执行结果
- 如果出错，会显示详细的错误信息

## 可用模块

代码工具在安全的沙箱环境中执行，可以使用以下模块：

### 内置函数
```python
print, len, str, int, float, bool
list, dict, tuple, set
range, enumerate, zip, map, filter
sum, min, max, abs, round
sorted, reversed, any, all
```

### 标准库模块
```python
import json          # JSON 处理
import datetime      # 日期时间
import math          # 数学运算
import random        # 随机数
```

## 编写规范

### 1. 函数命名
- 函数名可以任意命名
- 系统会自动查找第一个可调用的函数
- 建议使用描述性的函数名

### 2. 参数匹配
- 函数参数名必须与 Schema 中的属性名完全一致
- 参数类型应该与 Schema 中定义的类型匹配

### 3. 返回值
- 可以返回任何 JSON 可序列化的值
- 字符串、数字、布尔值、列表、字典等
- 建议返回有意义的结果或错误信息

### 4. 错误处理
```python
def safe_function(param):
    """带错误处理的函数"""
    try:
        # 你的代码
        result = do_something(param)
        return result
    except ValueError as e:
        return f"参数错误: {str(e)}"
    except Exception as e:
        return f"执行错误: {str(e)}"
```

## 示例集合

### 1. 文本处理

```python
def process_text(text, operation):
    """文本处理工具"""
    if operation == "uppercase":
        return text.upper()
    elif operation == "lowercase":
        return text.lower()
    elif operation == "reverse":
        return text[::-1]
    elif operation == "word_count":
        return len(text.split())
    else:
        return text
```

### 2. 数据统计

```python
def calculate_stats(numbers):
    """计算数字列表的统计信息"""
    if not numbers:
        return "列表为空"
    
    return {
        "count": len(numbers),
        "sum": sum(numbers),
        "average": sum(numbers) / len(numbers),
        "min": min(numbers),
        "max": max(numbers)
    }
```

### 3. 随机生成

```python
import random

def generate_random(type, count):
    """生成随机数据"""
    if type == "number":
        return [random.randint(1, 100) for _ in range(count)]
    elif type == "letter":
        return [random.choice('ABCDEFGHIJKLMNOPQRSTUVWXYZ') for _ in range(count)]
    elif type == "password":
        chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'
        return ''.join(random.choice(chars) for _ in range(count))
    else:
        return []
```

### 4. JSON 处理

```python
import json

def parse_json(json_string, key):
    """解析 JSON 并提取指定键的值"""
    try:
        data = json.loads(json_string)
        return data.get(key, "键不存在")
    except json.JSONDecodeError:
        return "JSON 格式错误"
```

## 安全限制

为了保证系统安全，代码工具有以下限制：

1. **禁止的操作**
   - 文件系统访问（读写文件）
   - 网络请求（HTTP/HTTPS）
   - 系统命令执行
   - 导入未授权的模块

2. **执行超时**
   - 函数执行时间限制为 30 秒
   - 超时会自动终止

3. **内存限制**
   - 避免创建过大的数据结构
   - 避免无限循环

## 测试方法

### 方法1：前端测试按钮
1. 在工具卡片上点击"测试"按钮
2. 系统自动使用 Schema 中的 example 值
3. 查看执行结果

### 方法2：API 测试
```bash
cd backend
python test_code_tool.py
```

### 方法3：手动 API 调用
```python
import requests

# 测试工具
response = requests.post(
    "http://localhost:8000/api/ai-agents/tools/{tool_id}/test",
    headers={"Authorization": f"Bearer {token}"}
)

# 执行工具
response = requests.post(
    "http://localhost:8000/api/ai-agents/tools/{tool_id}/execute",
    json={"param1": "value1", "param2": "value2"},
    headers={"Authorization": f"Bearer {token}"}
)
```

## 常见问题

### Q: 为什么我的函数没有被执行？
A: 检查以下几点：
- 函数参数名是否与 Schema 一致
- 是否勾选了"这是一个代码工具"
- 函数代码是否有语法错误

### Q: 如何调试我的函数？
A: 
- 使用 `print()` 输出调试信息
- 在函数中添加 try-except 捕获错误
- 使用测试按钮快速验证

### Q: 可以调用外部 API 吗？
A: 目前不支持网络请求，但可以：
- 在后端添加专门的 API 工具
- 使用非代码工具类型，通过后端代理调用

### Q: 如何处理复杂的数据结构？
A: 
- 使用 JSON 模块处理 JSON 数据
- 返回字典或列表
- 确保返回值可以被 JSON 序列化

## 最佳实践

1. **添加文档字符串**
   ```python
   def my_function(param):
       """
       函数功能说明
       
       参数:
           param: 参数说明
       
       返回:
           返回值说明
       """
       pass
   ```

2. **提供示例值**
   在 Schema 中添加 `example` 字段，方便测试

3. **错误处理**
   使用 try-except 捕获可能的错误

4. **返回有意义的结果**
   返回清晰的结果或错误信息

5. **保持函数简单**
   一个函数只做一件事

## 数据库迁移

如果是从旧版本升级，需要运行迁移脚本：

```bash
cd backend
python migrate_add_tool_code.py
```

## API 文档

### 测试工具
```
POST /api/ai-agents/tools/{tool_id}/test
```

### 执行工具
```
POST /api/ai-agents/tools/{tool_id}/execute
Body: {"param1": "value1", "param2": "value2"}
```

## 总结

代码工具功能让你可以：
- 为 AI 提供自定义能力
- 快速实现业务逻辑
- 安全地执行代码
- 灵活扩展功能

开始创建你的第一个代码工具吧！🚀
