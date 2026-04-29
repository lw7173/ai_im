# 天气查询工具使用指南

## 概述

天气查询工具提供全国各城市的实时天气信息，包括温度、天气状况、湿度、风力、气压等详细数据。

## 功能特性

- ✅ 支持全国所有城市查询
- ✅ 实时天气数据
- ✅ 详细的天气信息（温度、湿度、风力、气压等）
- ✅ 未来天气预报
- ✅ 每3小时更新的实时数据
- ✅ 友好的天气助手

## 快速开始

### 1. 创建天气查询系统

```bash
cd backend
python create_weather_api_tool.py
```

这个脚本会自动：
1. 测试天气 API 连接
2. 创建天气查询工具
3. 创建天气助手（数字员工）

### 2. 验证安装

访问管理后台：
- 工具管理 → 查看"天气查询"工具
- 数字员工管理 → 查看"天气助手小智"

## 使用方法

### 方法1：直接调用 API

```bash
# 查询北京天气
curl http://localhost:8000/api/weather?city=北京

# 查询上海天气
curl http://localhost:8000/api/weather?city=上海
```

**响应示例：**
```json
{
  "success": true,
  "data": {
    "city": "北京",
    "date": "10/21",
    "day": "星期二",
    "high_temp": 24,
    "low_temp": 19,
    "current_temp": "23.8",
    "weather": "小雨",
    "description": "持续性的小雨天气。",
    "humidity": "85.9%",
    "wind_dir": "东北风",
    "wind_speed": "13.8m/s",
    "pressure": "1011.2hPa",
    "precipitation": "0.8mm",
    "cloud_cover": "98.4%",
    "summary": "北京天气：小雨，当前温度23.8°C，最高24°C，最低19°C，湿度85.9%，东北风，风速13.8m/s"
  }
}
```

### 方法2：在管理后台测试

1. 进入"工具管理"
2. 找到"天气查询"工具
3. 点击"测试"按钮（如果是代码工具）
4. 或者在"数字员工管理"中配置使用

### 方法3：与天气助手对话

在用户前端与"天气助手小智"对话：

**示例对话：**

```
用户: 你好，北京天气怎么样？
小智: 您好！让我帮您查询一下北京的天气...
      [调用天气查询工具]
      北京今天小雨，当前温度23.8°C，最高24°C，最低19°C。
      湿度较高85.9%，东北风13.8m/s。
      建议您出门带伞，注意防雨哦！

用户: 上海会下雨吗？
小智: 让我看看上海的天气情况...
      [调用天气查询工具]
      上海今天多云，温度18°C，湿度65%。
      目前没有降雨，不过建议带把伞以防万一。

用户: 广州适合穿什么衣服？
小智: 让我查询一下广州的天气...
      [调用天气查询工具]
      广州今天晴天，温度25°C，天气很好！
      建议穿短袖或薄长袖，早晚可以加件外套。
```

## API 文档

### 端点信息

**URL:** `GET /api/weather`

**参数：**
| 参数名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| city | string | 是 | 城市名称，例如：北京、上海、广州 |

**响应字段：**
| 字段 | 类型 | 说明 |
|------|------|------|
| success | boolean | 请求是否成功 |
| data.city | string | 城市名称 |
| data.date | string | 日期 |
| data.day | string | 星期 |
| data.high_temp | number | 最高温度（°C） |
| data.low_temp | number | 最低温度（°C） |
| data.current_temp | string | 当前温度（°C） |
| data.weather | string | 天气状况 |
| data.description | string | 天气描述 |
| data.humidity | string | 湿度 |
| data.wind_dir | string | 风向 |
| data.wind_speed | string | 风速 |
| data.pressure | string | 气压 |
| data.precipitation | string | 降水量 |
| data.cloud_cover | string | 云量 |
| data.summary | string | 天气摘要 |

## 支持的城市

### 直辖市
- 北京
- 上海
- 天津
- 重庆

### 省会城市
- 广州（广东）
- 杭州（浙江）
- 成都（四川）
- 武汉（湖北）
- 西安（陕西）
- 南京（江苏）
- 济南（山东）
- 郑州（河南）
- 长沙（湖南）
- 合肥（安徽）
- 南昌（江西）
- 福州（福建）
- 沈阳（辽宁）
- 长春（吉林）
- 哈尔滨（黑龙江）
- 石家庄（河北）
- 太原（山西）
- 昆明（云南）
- 贵阳（贵州）
- 兰州（甘肃）
- 西宁（青海）
- 银川（宁夏）
- 乌鲁木齐（新疆）
- 拉萨（西藏）
- 呼和浩特（内蒙古）
- 南宁（广西）
- 海口（海南）

### 其他主要城市
- 深圳、珠海、东莞、佛山（广东）
- 苏州、无锡、常州、南通（江苏）
- 宁波、温州、绍兴、嘉兴（浙江）
- 青岛、烟台、威海、潍坊（山东）
- 大连、鞍山（辽宁）
- 厦门、泉州、漳州（福建）
- 等等...

**注意：** 支持全国所有地级市和县级市。

## 天气助手配置

### 系统提示词

天气助手"小智"使用以下系统提示词：

```
你是一个专业的天气助手，名叫小智。你的职责是：
1. 帮助用户查询全国各城市的天气信息
2. 用友好、专业的语气回答用户的天气相关问题
3. 当用户询问天气时，使用天气查询工具获取实时数据
4. 根据天气情况给出合理的建议（如是否需要带伞、穿什么衣服等）

回答风格：
- 简洁明了，重点突出
- 友好亲切，像朋友一样
- 提供实用建议
```

### 自定义助手

你可以创建自己的天气助手：

1. 进入"数字员工管理"
2. 点击"创建新员工"
3. 配置：
   - 名称：自定义名称
   - 模型：选择 AI 模型
   - 系统提示词：自定义提示词
   - 工具：选择"天气查询"工具

## 集成到应用

### Python 示例

```python
import requests

def get_weather(city):
    """查询城市天气"""
    response = requests.get(
        "http://localhost:8000/api/weather",
        params={"city": city}
    )
    
    if response.status_code == 200:
        data = response.json()
        if data["success"]:
            return data["data"]
    return None

# 使用
weather = get_weather("北京")
if weather:
    print(f"{weather['city']}天气：{weather['weather']}")
    print(f"温度：{weather['current_temp']}°C")
    print(f"湿度：{weather['humidity']}")
```

### JavaScript 示例

```javascript
async function getWeather(city) {
  const response = await fetch(
    `http://localhost:8000/api/weather?city=${city}`
  );
  
  if (response.ok) {
    const data = await response.json();
    if (data.success) {
      return data.data;
    }
  }
  return null;
}

// 使用
const weather = await getWeather('北京');
if (weather) {
  console.log(`${weather.city}天气：${weather.weather}`);
  console.log(`温度：${weather.current_temp}°C`);
}
```

## 常见问题

### Q: 为什么查询失败？
A: 可能的原因：
1. 城市名称输入错误
2. API Key 失效
3. 网络连接问题
4. 天气服务暂时不可用

### Q: 支持哪些城市？
A: 支持全国所有地级市和县级市，输入城市名称即可。

### Q: 数据更新频率？
A: 天气数据每3小时更新一次，提供实时准确的天气信息。

### Q: 如何获取未来天气？
A: 当前 API 返回今天的天气数据，包含多个时间点的预报。

### Q: 可以查询国外城市吗？
A: 当前仅支持中国城市，不支持国外城市查询。

## 技术细节

### API Key
- Key: `2d5c904b712686d2`
- 存储位置: `backend/api/weather.py`

### 数据来源
- API 提供商: xxapi.cn
- 接口地址: https://v2.xxapi.cn/api/weatherDetails
- 文档: https://xxapi.cn/markdown/weatherDetails

### 限制
- 请求超时: 10秒
- 并发限制: 根据 API 提供商限制
- 免费额度: 根据 API 提供商政策

## 故障排查

### 1. API 连接失败
```bash
# 测试 API 连接
curl "https://v2.xxapi.cn/api/weatherDetails?city=北京" \
  -H "key: 2d5c904b712686d2"
```

### 2. 后端服务未启动
```bash
# 启动后端
cd backend
python main.py
```

### 3. 工具未创建
```bash
# 重新创建工具
cd backend
python create_weather_api_tool.py
```

## 更新日志

### v1.0.0 (2024-01-XX)
- ✅ 初始版本
- ✅ 支持全国城市查询
- ✅ 实时天气数据
- ✅ 天气助手小智

## 下一步计划

- [ ] 支持多日天气预报
- [ ] 添加天气预警功能
- [ ] 支持空气质量查询
- [ ] 添加天气图表展示
- [ ] 支持语音播报天气

---

**API Key:** 2d5c904b712686d2  
**文档更新:** 2024-01-XX  
**版本:** v1.0.0
