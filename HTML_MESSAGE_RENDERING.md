# 数字员工HTML消息渲染功能

## 功能说明

数字员工的回复内容现在支持HTML格式渲染，可以显示富文本内容，包括标题、列表、链接、代码块、表格等。

## 实现方式

### 前端渲染

使用React的 `dangerouslySetInnerHTML` 属性来渲染HTML内容：

```jsx
{isEmployee ? (
  // 数字员工的消息以HTML方式渲染
  <div 
    className="db-msg-text db-msg-html" 
    dangerouslySetInnerHTML={{ __html: msg.content }}
  />
) : (
  // 普通用户消息以纯文本渲染
  <div className="db-msg-text">{msg.content}</div>
)}
```

### 样式支持

添加了完整的HTML元素样式支持：

- **标题**：h1-h6，不同大小和字重
- **段落**：p标签，适当的间距
- **列表**：ul/ol，带缩进和间距
- **链接**：a标签，带颜色和悬停效果
- **代码**：code和pre标签，带背景色
- **引用**：blockquote，带左边框
- **表格**：table，带边框和表头样式
- **图片**：img，自适应大小
- **分隔线**：hr
- **强调**：strong/b，em/i

## 支持的HTML元素

### 文本格式

```html
<h1>一级标题</h1>
<h2>二级标题</h2>
<h3>三级标题</h3>
<p>段落文本</p>
<strong>粗体文本</strong>
<em>斜体文本</em>
```

### 列表

```html
<ul>
  <li>无序列表项1</li>
  <li>无序列表项2</li>
</ul>

<ol>
  <li>有序列表项1</li>
  <li>有序列表项2</li>
</ol>
```

### 链接

```html
<a href="https://example.com">链接文本</a>
```

### 代码

```html
<code>内联代码</code>

<pre><code>
代码块
多行代码
</code></pre>
```

### 引用

```html
<blockquote>
  这是一段引用文本
</blockquote>
```

### 表格

```html
<table>
  <thead>
    <tr>
      <th>列1</th>
      <th>列2</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td>数据1</td>
      <td>数据2</td>
    </tr>
  </tbody>
</table>
```

### 图片

```html
<img src="image-url.jpg" alt="图片描述" />
```

## 样式特点

### 数字员工消息样式

- **背景色**：渐变黄色（#fef3c7 到 #fed7aa）
- **边框**：金色边框（#fbbf24）
- **文字颜色**：深棕色（#78350f）
- **代码背景**：半透明深色
- **链接颜色**：红色（#dc2626）

### 普通用户消息样式

- **背景色**：灰色（#f3f4f6）
- **文字颜色**：深灰色（#111827）

### 自己的消息样式

- **背景色**：渐变蓝紫色（#4f46e5 到 #6366f1）
- **文字颜色**：白色
- **代码背景**：半透明白色

## 安全性考虑

### XSS防护

虽然使用了 `dangerouslySetInnerHTML`，但有以下安全措施：

1. **仅对数字员工消息启用**：普通用户消息仍然使用纯文本渲染
2. **后端控制**：HTML内容由后端AI生成，不是用户直接输入
3. **建议添加**：可以在后端添加HTML净化（sanitization）处理

### 推荐的后端处理

可以使用HTML净化库来过滤危险标签和属性：

```python
# Python示例
from bleach import clean

allowed_tags = [
    'h1', 'h2', 'h3', 'h4', 'h5', 'h6',
    'p', 'br', 'strong', 'em', 'b', 'i',
    'ul', 'ol', 'li',
    'a', 'code', 'pre',
    'blockquote', 'table', 'thead', 'tbody', 'tr', 'th', 'td',
    'img', 'hr'
]

allowed_attributes = {
    'a': ['href', 'title'],
    'img': ['src', 'alt', 'title']
}

safe_html = clean(
    html_content,
    tags=allowed_tags,
    attributes=allowed_attributes,
    strip=True
)
```

## 使用示例

### 示例1：简单文本和标题

**后端返回**：
```html
<h2>天气查询结果</h2>
<p>北京今天的天气：晴，温度 15-25°C</p>
```

**前端显示**：
- 显示二级标题"天气查询结果"
- 显示段落文本

### 示例2：列表

**后端返回**：
```html
<h3>今日待办事项</h3>
<ul>
  <li>完成项目报告</li>
  <li>参加团队会议</li>
  <li>回复客户邮件</li>
</ul>
```

**前端显示**：
- 显示三级标题
- 显示带项目符号的列表

### 示例3：代码块

**后端返回**：
```html
<p>这是一个Python示例：</p>
<pre><code>def hello():
    print("Hello, World!")
</code></pre>
```

**前端显示**：
- 显示说明文本
- 显示带背景色的代码块

### 示例4：表格

**后端返回**：
```html
<h3>销售数据</h3>
<table>
  <thead>
    <tr>
      <th>产品</th>
      <th>销量</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td>产品A</td>
      <td>100</td>
    </tr>
    <tr>
      <td>产品B</td>
      <td>150</td>
    </tr>
  </tbody>
</table>
```

**前端显示**：
- 显示标题
- 显示格式化的表格

## 流式输出支持

流式输出的消息也支持HTML渲染：

```jsx
<div 
  className="db-msg-text db-msg-html" 
  dangerouslySetInnerHTML={{ __html: streamingMessage.content }}
/>
{isStreaming && <span className="db-cursor">|</span>}
```

**注意**：光标（`|`）显示在HTML内容外部，避免与 `dangerouslySetInnerHTML` 冲突。

## 修改的文件

1. **`user_frontend/src/pages/Dashboard.jsx`**
   - 添加HTML渲染逻辑
   - 区分数字员工消息和普通消息
   - 修复流式输出的光标显示

2. **`user_frontend/src/pages/Dashboard.css`**
   - 添加 `.db-msg-html` 样式类
   - 支持所有常用HTML元素
   - 针对不同消息类型的样式调整

## 测试建议

### 测试场景

1. **基本HTML元素**
   - 测试标题、段落、列表
   - 验证样式是否正确

2. **复杂内容**
   - 测试表格、代码块
   - 验证布局是否正常

3. **链接和图片**
   - 测试链接是否可点击
   - 测试图片是否正确显示

4. **流式输出**
   - 测试HTML内容的流式显示
   - 验证光标位置是否正确

5. **混合内容**
   - 测试包含多种元素的消息
   - 验证整体显示效果

### 测试步骤

1. 修改后端，让数字员工返回HTML格式的内容
2. 在聊天界面@数字员工
3. 观察回复是否正确渲染为HTML
4. 检查样式是否美观
5. 测试不同类型的HTML元素

## 后端集成建议

### 方式1：直接返回HTML

```python
# 在数字员工回复中直接返回HTML
reply = "<h3>查询结果</h3><p>北京天气：晴</p>"
```

### 方式2：Markdown转HTML

```python
import markdown

# 将Markdown转换为HTML
md_content = """
### 查询结果
北京天气：晴

- 温度：15-25°C
- 湿度：60%
"""

html_content = markdown.markdown(md_content)
```

### 方式3：模板渲染

```python
from jinja2 import Template

template = Template("""
<h3>{{ title }}</h3>
<ul>
{% for item in items %}
  <li>{{ item }}</li>
{% endfor %}
</ul>
""")

html_content = template.render(
    title="查询结果",
    items=["项目1", "项目2", "项目3"]
)
```

## 注意事项

1. **性能**：大量HTML内容可能影响渲染性能，建议限制内容长度
2. **安全**：务必在后端进行HTML净化处理
3. **兼容性**：确保HTML内容在不同浏览器中显示一致
4. **可访问性**：使用语义化HTML标签，提高可访问性
5. **移动端**：确保HTML内容在移动设备上也能正常显示

## 未来优化

1. **Markdown支持**：添加Markdown到HTML的自动转换
2. **代码高亮**：为代码块添加语法高亮
3. **LaTeX支持**：支持数学公式渲染
4. **图表支持**：支持嵌入式图表（如Chart.js）
5. **自定义组件**：支持特殊的交互式组件

## 相关文档

- [FIX_EMPLOYEE_REPLY_DISPLAY.md](./FIX_EMPLOYEE_REPLY_DISPLAY.md) - 消息显示修复
- [CHAT_FEATURES_GUIDE.md](./CHAT_FEATURES_GUIDE.md) - 聊天功能指南
- [DIGITAL_EMPLOYEE_IN_GROUP.md](./DIGITAL_EMPLOYEE_IN_GROUP.md) - 数字员工功能
