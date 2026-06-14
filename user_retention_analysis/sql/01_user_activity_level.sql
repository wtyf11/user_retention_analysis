-- =====================================================
-- 用户活跃度分层分析
-- 统计周期：最近30天
-- 分层标准：
--   高活用户：30天内登录 >= 20 次
--   中活用户：30天内登录 10-19 次
--   低活用户：30天内登录 < 10 次
-- =====================================================

-- 1. 用户活跃度分层统计
SELECT 
    CASE 
        WHEN login_cnt >= 20 THEN '高活用户'
        WHEN login_cnt >= 10 THEN '中活用户'
        ELSE '低活用户'
    END AS activity_level,
    COUNT(DISTINCT user_id) AS user_cnt,
    COUNT(*) AS total_logins,
    ROUND(COUNT(*) / COUNT(DISTINCT user_id), 2) AS avg_logins_per_user
FROM (
    -- 计算每个用户的30天登录次数
    SELECT 
        user_id,
        COUNT(*) AS login_cnt
    FROM user_login
    WHERE login_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
    GROUP BY user_id
) t
GROUP BY 
    CASE 
        WHEN login_cnt >= 20 THEN '高活用户'
        WHEN login_cnt >= 10 THEN '中活用户'
        ELSE '低活用户'
    END
ORDER BY 
    CASE activity_level 
        WHEN '高活用户' THEN 1 
        WHEN '中活用户' THEN 2 
        ELSE 3 
    END;

-- 2. 各分层用户画像（性别、年龄、城市分布）
SELECT 
    CASE 
        WHEN login_cnt >= 20 THEN '高活用户'
        WHEN login_cnt >= 10 THEN '中活用户'
        ELSE '低活用户'
    END AS activity_level,
    u.gender,
    u.age_group,
    u.city,
    COUNT(DISTINCT u.user_id) AS user_cnt
FROM users u
INNER JOIN (
    SELECT user_id, COUNT(*) AS login_cnt
    FROM user_login
    WHERE login_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
    GROUP BY user_id
) t ON u.user_id = t.user_id
GROUP BY 
    CASE 
        WHEN login_cnt >= 20 THEN '高活用户'
        WHEN login_cnt >= 10 THEN '中活用户'
        ELSE '低活用户'
    END,
    u.gender, u.age_group, u.city
ORDER BY activity_level, user_cnt DESC;

-- 3. 高活用户设备偏好
SELECT 
    activity_level,
    device_type,
    COUNT(*) AS login_cnt,
    ROUND(COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY activity_level), 4) AS ratio
FROM (
    SELECT 
        l.user_id,
        l.device_type,
        CASE 
            WHEN login_cnt >= 20 THEN '高活用户'
            WHEN login_cnt >= 10 THEN '中活用户'
            ELSE '低活用户'
        END AS activity_level
    FROM user_login l
    INNER JOIN (
        SELECT user_id, COUNT(*) AS login_cnt
        FROM user_login
        WHERE login_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
        GROUP BY user_id
    ) t ON l.user_id = t.user_id
    WHERE l.login_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
) t
GROUP BY activity_level, device_type
ORDER BY activity_level, login_cnt DESC;

-- 4. 活跃度趋势（每周变化）
SELECT 
    CONCAT(YEAR(login_date), '-', LPAD(WEEK(login_date), 2, '0')) AS year_week,
    COUNT(DISTINCT user_id) AS active_users,
    COUNT(*) AS total_logins,
    ROUND(COUNT(*) / COUNT(DISTINCT user_id), 2) AS logins_per_user
FROM user_login
GROUP BY YEAR(login_date), WEEK(login_date)
ORDER BY year_week;
