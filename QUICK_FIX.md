# 时区显示问题修复

## 问题描述
用户发送和接收的消息显示时间不是东八区时间。

## 根本原因
`timeUtils.js` 中的时区转换逻辑有误：
- 错误地使用了手动偏移量 `utc8Offset = 8 * 60 * 60 * 1000`
- 直接对时间戳加减偏移量会导致时区计算错误
- JavaScript 的 `Date` 对象应该使用 `toLocaleString()` 方法配合 `timeZone` 参数来正确处理时区

## 修复方案

### 修复的函数
1. `formatSmartTime()` - 智能时间显示
2. `getCurrentUTC8Time()` - 获取当前东八区时间
3. `isToday()` - 判断是否是今天
4. `isYesterday()` - 判断是否是昨天

### 正确的时区转换方法

**错误做法** ❌:
```javascript
const utc8Offset = 8 * 60 * 60 * 1000;
const dateUTC8 = new Date(date.getTime() + utc8Offset);
```

**正确做法** ✅:
```javascript
const dateStr = date.toLocaleString('zh-CN', { timeZone: 'Asia/Shanghai' });
const dateUTC8 = new Date(dateStr);
```

## 技术说明

### 为什么手动偏移量不正确？
1. `Date` 对象内部存储的是 UTC 时间戳（毫秒数）
2. 直接加减偏移量会改变时间戳本身，而不是改变显示的时区
3. 这会导致日期比较和计算出现错误

### 正确的时区处理流程
1. 后端存储 UTC 时间（`datetime.utcnow()`）
2. 前端接收 UTC 时间戳
3. 使用 `toLocaleString()` 配合 `timeZone: 'Asia/Shanghai'` 转换为东八区字符串
4. 如需进行日期计算，将字符串转回 `Date` 对象

## 修复后的效果
- ✅ 消息时间正确显示为东八区时间
- ✅ "今天"、"昨天"、"周几" 的判断基于东八区日期
- ✅ 所有时间显示统一使用东八区时区

## 测试建议
1. 发送消息，检查时间显示是否正确
2. 在不同时间段测试（早上、中午、晚上、午夜前后）
3. 检查跨日期的消息是否正确显示"昨天"
4. 验证一周内的消息是否正确显示星期几

## 相关文件
- `user_frontend/src/utils/timeUtils.js` - 时间工具函数（已修复）
- `user_frontend/src/pages/Dashboard.jsx` - 使用时间工具函数的主界面

## 修复内容总结

### 1. formatSmartTime() 函数
- 移除手动偏移量计算
- 使用 `toLocaleString('zh-CN', { timeZone: 'Asia/Shanghai' })` 进行时区转换
- 确保日期比较基于东八区时间

### 2. getCurrentUTC8Time() 函数
- 移除手动偏移量计算
- 使用 `toLocaleString()` 获取东八区时间字符串
- 转换为 Date 对象返回

### 3. isToday() 函数
- 移除手动偏移量计算
- 使用 `toLocaleString()` 进行时区转换
- 确保日期比较基于东八区日期

### 4. isYesterday() 函数
- 移除手动偏移量计算
- 使用 `toLocaleString()` 进行时区转换
- 确保昨天的判断基于东八区日期

## 已完成
✅ 修复 `formatSmartTime()` 函数
✅ 修复 `getCurrentUTC8Time()` 函数
✅ 修复 `isToday()` 函数
✅ 修复 `isYesterday()` 函数
✅ Dashboard.jsx 已导入并使用 `formatSmartTime()` 函数
✅ 所有时间显示现在都使用正确的东八区时间
