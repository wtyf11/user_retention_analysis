# 用户留存与转化分析（SQL）

## 项目概述

分析电商平台用户登录及购买行为，计算核心留存指标，定位用户流失关键节点。

## 数据说明

### 数据表结构

| 表名 | 说明 | 主要字段 |
|------|------|----------|
| `users` | 用户信息表 | user_id, reg_date, city, gender, age_group |
| `user_login` | 登录记录表 | login_id, user_id, login_date, login_hour, device_type |
| `user_behavior` | 用户行为表 | behavior_id, user_id, behavior_date, behavior_type, product_id, category, price |
| `orders` | 订单表 | order_id, user_id, order_date, pay_date, order_status, total_amount |

### 行为类型

- `browse` - 浏览商品
- `add_cart` - 加入购物车
- `purchase` - 完成支付

## SQL脚本说明

| 文件 | 内容 |
|------|------|
| `00_init.sql` | 建表语句和模拟数据 |
| `01_user_activity_level.sql` | 用户活跃度分层（高/中/低活） |
| `02_retention_rate.sql` | 留存率计算（次日/7日/14日/30日） |
| `03_conversion_funnel.sql` | 购买转化漏斗（浏览→加购→支付） |
| `04_consecutive_login.sql` | 连续登录分析（窗口函数LAG） |
| `05_repurchase_interval.sql` | 复购间隔分析（自连接） |

## 核心指标

### 用户分层标准

- **高活用户**：30天内登录 ≥ 20 次
- **中活用户**：30天内登录 10-19 次
- **低活用户**：30天内登录 < 10 次

### 留存率

- **次日留存率**：新增用户中，第二天仍登录的比例
- **7日留存率**：新增用户中，第7天仍登录的比例

### 转化漏斗

```
浏览商品 → 加入购物车 → 完成支付
```

## 分析结论

1. **留存率衰减**：次日留存约32%，7日留存降至11%，用户流失主要发生在首周
2. **转化瓶颈**：加购到支付转化率仅45%，支付流程存在优化空间
3. **复购特征**：约40%复购用户发生在14天内，是做召回营销的关键窗口期

## 使用方式

```bash
# 在MySQL中执行
source 00_init.sql      # 初始化数据
source 01_user_activity_level.sql   # 用户分层
source 02_retention_rate.sql        # 留存率
source 03_conversion_funnel.sql     # 转化漏斗
source 04_consecutive_login.sql     # 连续登录
source 05_repurchase_interval.sql   # 复购分析
```

## 技术要点

- 窗口函数：`LAG`, `ROW_NUMBER()`, `DATEDIFF`
- 自连接：计算复购间隔
- 分组聚合：留存率、转化率计算
- CTE（公用表表达式）：简化复杂查询

## 工具

- MySQL 8.0+
- Navicat / MySQL Workbench
- Excel（绘制留存曲线和漏斗图）
