-- =====================================================
-- 用户留存率分析
-- 次日留存率：当天新增用户中，第二天仍登录的用户比例
-- 7日留存率：当天新增用户中，第7天仍登录的用户比例
-- =====================================================

-- 1. 次日留存率计算
SELECT 
    reg_date AS dt,
    COUNT(DISTINCT user_id) AS new_users,
    COUNT(DISTINCT CASE WHEN login_date = DATE_ADD(reg_date, INTERVAL 1 DAY) THEN user_id END) AS retained_d1,
    ROUND(COUNT(DISTINCT CASE WHEN login_date = DATE_ADD(reg_date, INTERVAL 1 DAY) THEN user_id END) / COUNT(DISTINCT user_id), 4) AS d1_retention_rate
FROM users u
LEFT JOIN user_login l ON u.user_id = l.user_id
GROUP BY reg_date
ORDER BY reg_date;

-- 2. 7日留存率计算
SELECT 
    reg_date AS dt,
    COUNT(DISTINCT user_id) AS new_users,
    COUNT(DISTINCT CASE WHEN login_date = DATE_ADD(reg_date, INTERVAL 7 DAY) THEN user_id END) AS retained_d7,
    ROUND(COUNT(DISTINCT CASE WHEN login_date = DATE_ADD(reg_date, INTERVAL 7 DAY) THEN user_id END) / COUNT(DISTINCT user_id), 4) AS d7_retention_rate
FROM users u
LEFT JOIN user_login l ON u.user_id = l.user_id
GROUP BY reg_date
ORDER BY reg_date;

-- 3. 综合留存率（支持任意N日留存）
-- 使用存储过程或参数化查询更灵活，这里展示2日、3日、14日、30日
SELECT 
    reg_date AS dt,
    COUNT(DISTINCT user_id) AS new_users,
    -- 2日留存
    COUNT(DISTINCT CASE WHEN login_date = DATE_ADD(reg_date, INTERVAL 2 DAY) THEN user_id END) AS retained_d2,
    ROUND(COUNT(DISTINCT CASE WHEN login_date = DATE_ADD(reg_date, INTERVAL 2 DAY) THEN user_id END) / COUNT(DISTINCT user_id), 4) AS d2_rate,
    -- 3日留存
    COUNT(DISTINCT CASE WHEN login_date = DATE_ADD(reg_date, INTERVAL 3 DAY) THEN user_id END) AS retained_d3,
    ROUND(COUNT(DISTINCT CASE WHEN login_date = DATE_ADD(reg_date, INTERVAL 3 DAY) THEN user_id END) / COUNT(DISTINCT user_id), 4) AS d3_rate,
    -- 14日留存
    COUNT(DISTINCT CASE WHEN login_date = DATE_ADD(reg_date, INTERVAL 14 DAY) THEN user_id END) AS retained_d14,
    ROUND(COUNT(DISTINCT CASE WHEN login_date = DATE_ADD(reg_date, INTERVAL 14 DAY) THEN user_id END) / COUNT(DISTINCT user_id), 4) AS d14_rate,
    -- 30日留存
    COUNT(DISTINCT CASE WHEN login_date = DATE_ADD(reg_date, INTERVAL 30 DAY) THEN user_id END) AS retained_d30,
    ROUND(COUNT(DISTINCT CASE WHEN login_date = DATE_ADD(reg_date, INTERVAL 30 DAY) THEN user_id END) / COUNT(DISTINCT user_id), 4) AS d30_rate
FROM users u
LEFT JOIN user_login l ON u.user_id = l.user_id
WHERE reg_date >= '2024-01-01' AND reg_date <= '2024-02-01'
GROUP BY reg_date
ORDER BY reg_date;

-- 4. 平均留存率汇总
SELECT 
    '次日留存' AS metric, ROUND(AVG(d1_rate), 4) AS avg_rate
FROM (
    SELECT 
        reg_date,
        COUNT(DISTINCT user_id) AS new_users,
        COUNT(DISTINCT CASE WHEN login_date = DATE_ADD(reg_date, INTERVAL 1 DAY) THEN user_id END) AS retained,
        ROUND(COUNT(DISTINCT CASE WHEN login_date = DATE_ADD(reg_date, INTERVAL 1 DAY) THEN user_id END) / COUNT(DISTINCT user_id), 4) AS d1_rate
    FROM users u
    LEFT JOIN user_login l ON u.user_id = l.user_id
    GROUP BY reg_date
) t
UNION ALL
SELECT '7日留存', ROUND(AVG(d7_rate), 4)
FROM (
    SELECT 
        reg_date,
        COUNT(DISTINCT CASE WHEN login_date = DATE_ADD(reg_date, INTERVAL 7 DAY) THEN user_id END) / COUNT(DISTINCT user_id) AS d7_rate
    FROM users u
    LEFT JOIN user_login l ON u.user_id = l.user_id
    GROUP BY reg_date
) t;

-- 5. 留存曲线（展示留存率衰减趋势）
SELECT 
    day_num,
    ROUND(AVG(retention_rate), 4) AS avg_retention_rate
FROM (
    SELECT 
        user_id,
        reg_date,
        DATEDIFF(login_date, reg_date) AS day_num,
        1.0 AS retention_rate
    FROM users u
    INNER JOIN user_login l ON u.user_id = l.user_id
    WHERE DATEDIFF(login_date, reg_date) BETWEEN 1 AND 30
) t
WHERE day_num IN (1, 2, 3, 4, 5, 6, 7, 14, 21, 30)
GROUP BY day_num
ORDER BY day_num;
