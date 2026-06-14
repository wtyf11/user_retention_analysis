-- =====================================================
-- 连续登录分析
-- 使用窗口函数LAG识别连续登录用户
-- =====================================================

-- 1. 识别每日登录用户及其前一天登录状态
SELECT 
    user_id,
    login_date,
    LAG(login_date) OVER (PARTITION BY user_id ORDER BY login_date) AS prev_login_date,
    CASE 
        WHEN DATEDIFF(login_date, LAG(login_date) OVER (PARTITION BY user_id ORDER BY login_date)) = 1 
        THEN '连续登录'
        WHEN LAG(login_date) OVER (PARTITION BY user_id ORDER BY login_date) IS NULL 
        THEN '首次登录'
        ELSE '中断'
    END AS login_status
FROM user_login
ORDER BY user_id, login_date;

-- 2. 统计用户最长连续登录天数
WITH login_diff AS (
    SELECT 
        user_id,
        login_date,
        login_date - ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY login_date) AS grp
    FROM (
        SELECT DISTINCT user_id, login_date FROM user_login
    ) t
)
SELECT 
    user_id,
    MAX(grp_cnt) AS max_consecutive_days
FROM (
    SELECT 
        user_id,
        grp,
        COUNT(*) AS grp_cnt
    FROM login_diff
    GROUP BY user_id, grp
) t
GROUP BY user_id
ORDER BY max_consecutive_days DESC
LIMIT 10;

-- 3. 连续登录N天的用户数分布
WITH login_diff AS (
    SELECT 
        user_id,
        login_date,
        login_date - ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY login_date) AS grp
    FROM (
        SELECT DISTINCT user_id, login_date FROM user_login
    ) t
),
consecutive_days AS (
    SELECT 
        user_id,
        COUNT(*) AS consecutive_days
    FROM login_diff
    GROUP BY user_id, grp
)
SELECT 
    consecutive_days,
    COUNT(DISTINCT user_id) AS user_cnt
FROM consecutive_days
GROUP BY consecutive_days
ORDER BY consecutive_days;

-- 4. 本周连续登录用户 vs 上周
WITH this_week_logins AS (
    SELECT DISTINCT user_id, login_date
    FROM user_login
    WHERE YEARWEEK(login_date) = YEARWEEK(CURDATE())
),
last_week_logins AS (
    SELECT DISTINCT user_id, login_date
    FROM user_login
    WHERE YEARWEEK(login_date) = YEARWEEK(DATE_SUB(CURDATE(), INTERVAL 1 WEEK))
),
consecutive_users AS (
    SELECT user_id
    FROM this_week_logins t
    WHERE EXISTS (
        SELECT 1 FROM last_week_logins l 
        WHERE t.user_id = l.user_id
    )
    GROUP BY user_id
    HAVING COUNT(DISTINCT t.login_date) >= 5  -- 本周至少登录5天
)
SELECT 
    '本周活跃老用户' AS metric,
    COUNT(DISTINCT user_id) AS user_cnt
FROM consecutive_users
UNION ALL
SELECT 
    '本周新用户',
    COUNT(DISTINCT user_id)
FROM this_week_logins
WHERE user_id NOT IN (SELECT user_id FROM last_week_logins);

-- 5. 识别连续登录中断的用户
WITH login_with_prev AS (
    SELECT 
        user_id,
        login_date,
        LAG(login_date) OVER (PARTITION BY user_id ORDER BY login_date) AS prev_date
    FROM user_login
),
interruptions AS (
    SELECT 
        user_id,
        login_date,
        prev_date,
        DATEDIFF(login_date, prev_date) AS gap_days
    FROM login_with_prev
    WHERE prev_date IS NOT NULL
)
SELECT 
    gap_days AS 中断天数,
    COUNT(DISTINCT user_id) AS 受影响用户数
FROM interruptions
WHERE gap_days > 1
GROUP BY gap_days
ORDER BY gap_days;
