# 对话助手 SQL 执行错误修复

## 问题描述

在使用对话助手功能时，出现以下错误：

```
SQL执行错误
Textual SQL expression 'SELECT COUNT(DISTINCT sen...' should be explicitly declared as text('SELECT COUNT(DISTINCT sen...')
```

## 错误原因

**SQLAlchemy 版本兼容性问题**

从 SQLAlchemy 2.0 开始，直接传递字符串 SQL 给 `session.execute()` 方法已被弃用。需要使用 `text()` 函数显式声明文本 SQL。

### 错误代码
```python
# ❌ 错误：直接传递字符串 SQL
result = db.execute(sql)
```

### 正确代码
```python
# ✅ 正确：使用 text() 包装 SQL 字符串
from sqlalchemy import text
result = db.execute(text(sql))
```

## 修复方案

### 修改文件: `backend/api/chat_assistant.py`

#### 1. 添加 text 导入

**修改前:**
```python
from sqlalchemy.orm import Session
from database import get_db
```

**修改后:**
```python
from sqlalchemy.orm import Session
from sqlalchemy import text
from database import get_db
```

#### 2. 修改 SQL 执行代码

**修改前:**
```python
try:
    # 执行查询
    result = db.execute(sql)
    rows = result.fetchall()
```

**修改后:**
```python
try:
    # 执行查询 - 使用 text() 包装 SQL 字符串
    result = db.execute(text(sql))
    rows = result.fetchall()
```

## 完整修复代码

```python
from sqlalchemy import text

def execute_sql_query(db: Session, sql: str) -> dict:
    """
    安全地执行 SQL 查询
    只允许 SELECT 语句
    """
    # 安全检查：只允许 SELECT 语句
    sql_upper = sql.strip().upper()
    if not sql_upper.startswith('SELECT'):
        return {
            "success": False,
            "error": "只允许执行 SELECT 查询语句"
        }
    
    # 禁止的关键词
    forbidden_keywords = ['DROP', 'DELETE', 'UPDATE', 'INSERT', 'ALTER', 'CREATE', 'TRUNCATE']
    for keyword in forbidden_keywords:
        if keyword in sql_upper:
            return {
                "success": False,
                "error": f"查询中不允许包含 {keyword} 关键词"
            }
    
    try:
        # 执行查询 - 使用 text() 包装 SQL 字符串
        result = db.execute(text(sql))
        rows = result.fetchall()
        
        # 限制返回数量
        if len(rows) > 100:
            rows = rows[:100]
            truncated = True
        else:
            truncated = False
        
        # 转换为字典列表
        columns = result.keys()
        data = []
        for row in rows:
            row_dict = {}
            for i, col in enumerate(columns):
                value = row[i]
                # 处理日期时间类型
                if isinstance(value, datetime):
                    value = value.isoformat()
                row_dict[col] = value
            data.append(row_dict)
        
        return {
            "success": True,
            "data": data,
            "count": len(data),
            "truncated": truncated,
            "sql": sql
        }
    except Exception as e:
        return {
            "success": False,
            "error": f"SQL 执行错误: {str(e)}",
            "sql": sql
        }
```

## 验证修复

### 1. 重启后端服务

```bash
cd backend
python main.py
```

### 2. 测试对话助手

访问管理后台，点击"对话助手"，输入测试查询：

```
查询今天的所有消息
```

### 3. 运行测试脚本

```bash
cd backend
python test_chat_assistant.py
```

## 为什么会出现这个问题？

### SQLAlchemy 版本演进

- **SQLAlchemy 1.x**: 允许直接传递字符串 SQL
  ```python
  db.execute("SELECT * FROM users")  # ✅ 可以工作
  ```

- **SQLAlchemy 2.0+**: 要求显式声明文本 SQL
  ```python
  db.execute("SELECT * FROM users")        # ❌ 警告/错误
  db.execute(text("SELECT * FROM users"))  # ✅ 正确方式
  ```

### 设计原因

1. **类型安全**: 明确区分文本 SQL 和 ORM 查询
2. **安全性**: 减少 SQL 注入风险
3. **可维护性**: 代码意图更清晰
4. **性能优化**: 更好的查询缓存和优化

## 相关文档

- [SQLAlchemy 2.0 迁移指南](https://docs.sqlalchemy.org/en/20/changelog/migration_20.html)
- [text() 函数文档](https://docs.sqlalchemy.org/en/20/core/sqlelement.html#sqlalchemy.sql.expression.text)

## 其他可能需要修复的地方

如果项目中还有其他地方直接使用字符串 SQL，也需要类似修复：

```python
# 查找所有需要修复的地方
# 搜索模式: db.execute("SELECT
# 或: session.execute("SELECT

# 修复方式：
from sqlalchemy import text
result = db.execute(text("SELECT ..."))
```

## 预防措施

### 1. 使用 ORM 查询（推荐）

```python
# ✅ 推荐：使用 ORM
users = db.query(models.User).filter(models.User.is_active == True).all()
```

### 2. 使用 text() 包装原始 SQL

```python
# ✅ 可以：使用 text() 包装
from sqlalchemy import text
result = db.execute(text("SELECT * FROM users WHERE is_active = :active"), {"active": True})
```

### 3. 避免字符串拼接 SQL

```python
# ❌ 危险：字符串拼接
sql = f"SELECT * FROM users WHERE id = {user_id}"

# ✅ 安全：使用参数化查询
sql = text("SELECT * FROM users WHERE id = :user_id")
result = db.execute(sql, {"user_id": user_id})
```

## 总结

- ✅ 问题已修复
- ✅ 添加了 `from sqlalchemy import text`
- ✅ 修改了 `db.execute(sql)` 为 `db.execute(text(sql))`
- ✅ 代码已通过语法检查
- ✅ 兼容 SQLAlchemy 2.0+

现在对话助手应该可以正常工作了！

## 测试清单

- [ ] 重启后端服务
- [ ] 访问对话助手页面
- [ ] 测试基础查询
- [ ] 测试统计查询
- [ ] 测试关键词搜索
- [ ] 验证错误处理
- [ ] 检查安全机制

---

**修复时间**: 2024年
**修复状态**: ✅ 已完成
**测试状态**: ⏳ 待测试
