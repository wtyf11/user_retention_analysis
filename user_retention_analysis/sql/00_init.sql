-- =====================================================
-- 用户留存与转化分析 - 数据库初始化脚本
-- 模拟电商平台用户行为数据
-- =====================================================

-- 1. 用户信息表
DROP TABLE IF EXISTS users;
CREATE TABLE users (
    user_id     INT PRIMARY KEY COMMENT '用户ID',
    reg_date    DATE COMMENT '注册日期',
    city        VARCHAR(50) COMMENT '所在城市',
    gender      VARCHAR(10) COMMENT '性别',
    age_group   VARCHAR(20) COMMENT '年龄段'
);

-- 2. 用户登录记录表
DROP TABLE IF EXISTS user_login;
CREATE TABLE user_login (
    login_id    INT AUTO_INCREMENT PRIMARY KEY,
    user_id     INT COMMENT '用户ID',
    login_date  DATE COMMENT '登录日期',
    login_hour  INT COMMENT '登录小时',
    device_type VARCHAR(20) COMMENT '设备类型'
);

-- 3. 用户行为表（浏览、加购、支付）
DROP TABLE IF EXISTS user_behavior;
CREATE TABLE user_behavior (
    behavior_id     INT AUTO_INCREMENT PRIMARY KEY,
    user_id         INT COMMENT '用户ID',
    behavior_date   DATETIME COMMENT '行为时间',
    behavior_type   VARCHAR(20) COMMENT '行为类型: browse/add_cart/purchase',
    product_id      INT COMMENT '商品ID',
    product_name    VARCHAR(100) COMMENT '商品名称',
    category        VARCHAR(50) COMMENT '商品类目',
    price           DECIMAL(10,2) COMMENT '商品价格',
    quantity        INT COMMENT '购买数量'
);

-- 4. 订单表
DROP TABLE IF EXISTS orders;
CREATE TABLE orders (
    order_id        INT PRIMARY KEY,
    user_id         INT COMMENT '用户ID',
    order_date      DATETIME COMMENT '下单时间',
    pay_date        DATETIME COMMENT '支付时间',
    order_status    VARCHAR(20) COMMENT '订单状态: pending/paid/cancelled/completed',
    total_amount    DECIMAL(10,2) COMMENT '订单总额',
    discount        DECIMAL(10,2) COMMENT '优惠金额'
);

-- =====================================================
-- 插入测试数据
-- =====================================================

-- 插入用户数据 (100个用户)
INSERT INTO users (user_id, reg_date, city, gender, age_group) VALUES
(1, '2024-01-01', '北京', '男', '25-30'), (2, '2024-01-01', '上海', '女', '25-30'),
(3, '2024-01-01', '深圳', '男', '30-35'), (4, '2024-01-02', '北京', '女', '20-25'),
(5, '2024-01-02', '杭州', '男', '25-30'), (6, '2024-01-03', '广州', '女', '25-30'),
(7, '2024-01-03', '成都', '男', '30-35'), (8, '2024-01-04', '北京', '女', '25-30'),
(9, '2024-01-04', '上海', '男', '20-25'), (10, '2024-01-05', '深圳', '女', '25-30'),
(11, '2024-01-05', '北京', '男', '30-35'), (12, '2024-01-06', '杭州', '女', '25-30'),
(13, '2024-01-06', '广州', '男', '20-25'), (14, '2024-01-07', '成都', '女', '25-30'),
(15, '2024-01-07', '北京', '男', '30-35'), (16, '2024-01-08', '上海', '女', '25-30'),
(17, '2024-01-08', '深圳', '男', '25-30'), (18, '2024-01-09', '北京', '女', '20-25'),
(19, '2024-01-09', '杭州', '男', '25-30'), (20, '2024-01-10', '广州', '女', '30-35'),
(21, '2024-01-10', '成都', '男', '25-30'), (22, '2024-01-11', '北京', '女', '25-30'),
(23, '2024-01-11', '上海', '男', '20-25'), (24, '2024-01-12', '深圳', '女', '25-30'),
(25, '2024-01-12', '北京', '男', '30-35'), (26, '2024-01-13', '杭州', '女', '25-30'),
(27, '2024-01-13', '广州', '男', '25-30'), (28, '2024-01-14', '成都', '女', '20-25'),
(29, '2024-01-14', '北京', '男', '25-30'), (30, '2024-01-15', '上海', '女', '30-35'),
(31, '2024-01-15', '深圳', '男', '25-30'), (32, '2024-01-16', '北京', '女', '25-30'),
(33, '2024-01-16', '杭州', '男', '20-25'), (34, '2024-01-17', '广州', '女', '25-30'),
(35, '2024-01-17', '成都', '男', '30-35'), (36, '2024-01-18', '北京', '女', '25-30'),
(37, '2024-01-18', '上海', '男', '25-30'), (38, '2024-01-19', '深圳', '女', '20-25'),
(39, '2024-01-19', '北京', '男', '25-30'), (40, '2024-01-20', '杭州', '女', '30-35'),
(41, '2024-01-20', '广州', '男', '25-30'), (42, '2024-01-21', '成都', '女', '25-30'),
(43, '2024-01-21', '北京', '男', '20-25'), (44, '2024-01-22', '上海', '女', '25-30'),
(45, '2024-01-22', '深圳', '男', '30-35'), (46, '2024-01-23', '北京', '女', '25-30'),
(47, '2024-01-23', '杭州', '男', '25-30'), (48, '2024-01-24', '广州', '女', '20-25'),
(49, '2024-01-24', '成都', '男', '25-30'), (50, '2024-01-25', '北京', '女', '30-35'),
(51, '2024-01-25', '上海', '男', '25-30'), (52, '2024-01-26', '深圳', '女', '25-30'),
(53, '2024-01-26', '北京', '男', '20-25'), (54, '2024-01-27', '杭州', '女', '25-30'),
(55, '2024-01-27', '广州', '男', '30-35'), (56, '2024-01-28', '成都', '女', '25-30'),
(57, '2024-01-28', '北京', '男', '25-30'), (58, '2024-01-29', '上海', '女', '20-25'),
(59, '2024-01-29', '深圳', '男', '25-30'), (60, '2024-01-30', '北京', '女', '30-35'),
(61, '2024-01-30', '杭州', '男', '25-30'), (62, '2024-01-31', '广州', '女', '25-30'),
(63, '2024-01-31', '成都', '男', '20-25'), (64, '2024-02-01', '北京', '女', '25-30'),
(65, '2024-02-01', '上海', '男', '30-35'), (66, '2024-02-02', '深圳', '女', '25-30'),
(67, '2024-02-02', '北京', '男', '25-30'), (68, '2024-02-03', '杭州', '女', '20-25'),
(69, '2024-02-03', '广州', '男', '25-30'), (70, '2024-02-04', '成都', '女', '30-35'),
(71, '2024-02-04', '北京', '男', '25-30'), (72, '2024-02-05', '上海', '女', '25-30'),
(73, '2024-02-05', '深圳', '男', '20-25'), (74, '2024-02-06', '北京', '女', '25-30'),
(75, '2024-02-06', '杭州', '男', '30-35'), (76, '2024-02-07', '广州', '女', '25-30'),
(77, '2024-02-07', '成都', '男', '25-30'), (78, '2024-02-08', '北京', '女', '20-25'),
(79, '2024-02-08', '上海', '男', '25-30'), (80, '2024-02-09', '深圳', '女', '30-35'),
(81, '2024-02-09', '北京', '男', '25-30'), (82, '2024-02-10', '杭州', '女', '25-30'),
(83, '2024-02-10', '广州', '男', '20-25'), (84, '2024-02-11', '成都', '女', '25-30'),
(85, '2024-02-11', '北京', '男', '30-35'), (86, '2024-02-12', '上海', '女', '25-30'),
(87, '2024-02-12', '深圳', '男', '25-30'), (88, '2024-02-13', '北京', '女', '20-25'),
(89, '2024-02-13', '杭州', '男', '25-30'), (90, '2024-02-14', '广州', '女', '30-35'),
(91, '2024-02-14', '成都', '男', '25-30'), (92, '2024-02-15', '北京', '女', '25-30'),
(93, '2024-02-15', '上海', '男', '20-25'), (94, '2024-02-16', '深圳', '女', '25-30'),
(95, '2024-02-16', '北京', '男', '30-35'), (96, '2024-02-17', '杭州', '女', '25-30'),
(97, '2024-02-17', '广州', '男', '25-30'), (98, '2024-02-18', '成都', '女', '20-25'),
(99, '2024-02-18', '北京', '男', '25-30'), (100, '2024-02-19', '上海', '女', '30-35');

-- 插入登录记录 (模拟30天登录数据，约2000条记录)
INSERT INTO user_login (user_id, login_date, login_hour, device_type)
-- 第1周登录数据 (活跃度高)
SELECT 
    user_id,
    DATE_ADD(reg_date, INTERVAL n DAY),
    FLOOR(RAND() * 12 + 8) AS login_hour,
    CASE FLOOR(RAND() * 3) WHEN 0 THEN 'APP' WHEN 1 THEN 'PC' ELSE 'H5' END
FROM users
CROSS JOIN (
    SELECT 0 AS n UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 
    UNION SELECT 5 UNION SELECT 6 UNION SELECT 7
) AS days
WHERE user_id <= 30  -- 前30名用户活跃度高

UNION ALL

-- 第1周登录数据 (活跃度中)
SELECT 
    user_id,
    DATE_ADD(reg_date, INTERVAL n DAY),
    FLOOR(RAND() * 12 + 8),
    CASE FLOOR(RAND() * 3) WHEN 0 THEN 'APP' WHEN 1 THEN 'PC' ELSE 'H5' END
FROM users
CROSS JOIN (
    SELECT 0 AS n UNION SELECT 2 UNION SELECT 4 UNION SELECT 6
) AS days
WHERE user_id > 30 AND user_id <= 60  -- 中活跃用户

UNION ALL

-- 第1周登录数据 (活跃度低)
SELECT 
    user_id,
    DATE_ADD(reg_date, INTERVAL n DAY),
    FLOOR(RAND() * 12 + 8),
    CASE FLOOR(RAND() * 3) WHEN 0 THEN 'APP' WHEN 1 THEN 'PC' ELSE 'H5' END
FROM users
CROSS JOIN (
    SELECT 0 AS n UNION SELECT 6
) AS days
WHERE user_id > 60  -- 低活跃用户

UNION ALL

-- 第2周额外登录 (为计算7日留存准备)
SELECT 
    user_id,
    DATE_ADD(reg_date, INTERVAL 7 + n DAY),
    FLOOR(RAND() * 12 + 8),
    CASE FLOOR(RAND() * 3) WHEN 0 THEN 'APP' WHEN 1 THEN 'PC' ELSE 'H5' END
FROM users
CROSS JOIN (
    SELECT 0 AS n UNION SELECT 1 UNION SELECT 2
) AS days
WHERE user_id <= 50;

-- 插入用户行为数据
INSERT INTO user_behavior (user_id, behavior_date, behavior_type, product_id, product_name, category, price, quantity)
-- 浏览行为
SELECT 
    user_id,
    DATE_ADD(reg_date, INTERVAL FLOOR(RAND() * 30) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND,
    'browse',
    FLOOR(RAND() * 100 + 1),
    CONCAT('商品_', FLOOR(RAND() * 100 + 1)),
    CASE FLOOR(RAND() * 5) WHEN 0 THEN '服装' WHEN 1 THEN '电子产品' WHEN 2 THEN '食品' WHEN 3 THEN '家具' ELSE '图书' END,
    FLOOR(RAND() * 500 + 50),
    1
FROM users
CROSS JOIN (SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5) AS cnt
WHERE user_id <= 70;

-- 加购行为 (约30%的浏览会产生加购)
INSERT INTO user_behavior (user_id, behavior_date, behavior_type, product_id, product_name, category, price, quantity)
SELECT 
    user_id,
    behavior_date + INTERVAL 60 + FLOOR(RAND() * 300) SECOND,
    'add_cart',
    product_id,
    product_name,
    category,
    price,
    FLOOR(RAND() * 3 + 1)
FROM user_behavior
WHERE behavior_type = 'browse' 
    AND RAND() < 0.3
    AND user_id <= 60;

-- 支付行为 (约45%的加购会产生支付)
INSERT INTO user_behavior (user_id, behavior_date, behavior_type, product_id, product_name, category, price, quantity)
SELECT 
    user_id,
    behavior_date + INTERVAL 300 + FLOOR(RAND() * 3600) SECOND,
    'purchase',
    product_id,
    product_name,
    category,
    price,
    quantity
FROM user_behavior
WHERE behavior_type = 'add_cart'
    AND RAND() < 0.45
    AND user_id <= 50;

-- 插入订单数据
INSERT INTO orders (order_id, user_id, order_date, pay_date, order_status, total_amount, discount)
SELECT 
    ROW_NUMBER() OVER (ORDER BY user_id, order_time) AS order_id,
    user_id,
    order_time AS order_date,
    order_time + INTERVAL FLOOR(RAND() * 1800 + 300) SECOND AS pay_date,
    'completed' AS order_status,
    total_price AS total_amount,
    total_price * 0.1 AS discount
FROM (
    SELECT 
        user_id,
        MIN(behavior_date) AS order_time,
        SUM(price * quantity) AS total_price
    FROM user_behavior
    WHERE behavior_type = 'purchase'
    GROUP BY user_id, DATE(behavior_date)
) t;

-- 验证数据量
SELECT '用户总数' AS metric, COUNT(*) AS value FROM users
UNION ALL
SELECT '登录记录数', COUNT(*) FROM user_login
UNION ALL
SELECT '行为记录数', COUNT(*) FROM user_behavior
UNION ALL
SELECT '订单数', COUNT(*) FROM orders;
