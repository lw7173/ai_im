# 图表功能快速开始

## 🎯 快速安装

### 1. 安装后端依赖
```bash
cd backend
pip install -r requirements.txt
```

### 2. 安装前端依赖
```bash
cd admin_frontend
npm install
```

## 🚀 启动服务

### 1. 启动后端
```bash
cd backend
python main.py
```

### 2. 启动前端
```bash
cd admin_frontend
npm run dev
```

## 💡 快速测试

### 1. 访问对话助手
打开浏览器 → http://localhost:5174 → 登录 → 点击"对话助手"

### 2. 测试查询

#### 测试1: 柱状图
```
统计每个用户的消息数量
```
**预期**: SQL查询 → 柱状图 → AI分析

#### 测试2: 折线图
```
显示最近7天的消息量趋势
```
**预期**: SQL查询 → 折线图 → 趋势分析

#### 测试3: 饼图
```
统计各聊天室的消息占比
```
**预期**: SQL查询 → 饼图 → 占比分析

## 📊 查看效果

成功后你会看到：

1. ✅ SQL查询执行
2. ✅ 查询结果显示
3. ✅ **图表自动生成** ⬅️ 新功能！
4. ✅ AI分析总结

## 🔧 如果遇到问题

### 问题1: 没有生成图表
**解决**: 
- 使用统计类查询（包含"统计"、"对比"等关键词）
- 确保查询返回了多条记录

### 问题2: 图表显示错误
**解决**:
- 检查是否安装了echarts: `npm list echarts`
- 重启前端服务

### 问题3: 后端报错
**解决**:
- 检查是否安装了pyecharts: `pip list | grep pyecharts`
- 查看后端日志

## 📚 更多信息

- 完整指南: `CHAT_ASSISTANT_CHARTS_GUIDE.md`
- 使用文档: `CHAT_ASSISTANT_GUIDE.md`
- 技术实现: `CHAT_ASSISTANT_IMPLEMENTATION_SUMMARY.md`

## ✅ 检查清单

- [ ] 后端依赖已安装
- [ ] 前端依赖已安装
- [ ] 后端服务已启动
- [ ] 前端服务已启动
- [ ] 能看到SQL查询
- [ ] 能看到查询结果
- [ ] **能看到图表显示** ⬅️ 关键
- [ ] 能看到AI分析

---

**版本**: v1.1.0  
**更新**: 2024年  
**状态**: ✅ 就绪
