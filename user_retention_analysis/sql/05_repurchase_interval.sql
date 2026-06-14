-- =====================================================
-- 复购间隔分析
-- 使用自连接计算同一用户相邻订单的时间间隔
-- =====================================================

-- 1. 计算每个用户的相邻订单间隔
SELECT 
    o1.user_id,
    o1.order_id AS order_id_1,
    o1.order_date AS order_date_1,
    o2.order_id AS order_id_2,
    o2.order_date AS order_date_2,
    DATEDIFF(o2.order_date, o1.order_date) AS repurchase_days
FROM orders o1
INNER JOIN orders o2 ON o1.user_id = o2.user_id 
    AND o1.order_date < o2.order_date
    AND NOT EXISTS (
        -- 确保o1和o2是相邻订单（中间没有其他订单）
        SELECT 1 FROM orders o3
        WHERE o3.user_id = o1.user_id
            AND o3.order_date > o1.order_date
            AND o3.order_date < o2.order_date
    )
ORDER BY o1.user_id, o1.order_date;

-- 2. 用户复购间隔分布
WITH repurchase_intervals AS (
    SELECT 
        o1.user_id,
        DATEDIFF(o2.order_date, o1.order_date) AS repurchase_days
    FROM orders o1
    INNER JOIN orders o2 ON o1.user_id = o2.user_id 
        AND o1.order_date < o2.order_date
        AND NOT EXISTS (
            SELECT 1 FROM orders o3
            WHERE o3.user_id = o1.user_id
                AND o3.order_date > o1.order_date
                AND o3.order_date < o2.order_date
        )
)
SELECT 
    CASE 
        WHEN repurchase_days <= 7 THEN '7天内'
        WHEN repurchase_days <= 14 THEN '8-14天'
        WHEN repurchase_days <= 30 THEN '15-30天'
        WHEN repurchase_days <= 60 THEN '31-60天'
        ELSE '60天以上'
    END AS repurchase_range,
    COUNT(DISTINCT user_id) AS user_cnt,
    ROUND(COUNT(DISTINCT user_id) / SUM(COUNT(DISTINCT user_id)) OVER (), 4) AS ratio
FROM repurchase_intervals
GROUP BY 
    CASE 
        WHEN repurchase_days <= 7 THEN '7天内'
        WHEN repurchase_days <= 14 THEN '8-14天'
        WHEN repurchase_days <= 30 THEN '15-30天'
        WHEN repurchase_days <= 60 THEN '31-60天'
        ELSE '60天以上'
    END
ORDER BY 
    CASE repurchase_range
        WHEN '7天内' THEN 1
        WHEN '8-14天' THEN 2
        WHEN '15-30天' THEN 3
        WHEN '31-60天' THEN 4
        ELSE 5
    END;

-- 3. 平均复购间隔（按用户分组）
SELECT 
    user_id,
    COUNT(*) AS order_cnt,
    ROUND(AVG(repurchase_days), 2) AS avg_repurchase_days,
    MIN(repurchase_days) AS min_repurchase_days,
    MAX(repurchase_days) AS max_repurchase_days
FROM (
    SELECT 
        o1.user_id,
        DATEDIFF(o2.order_date, o1.order_date) AS repurchase_days
    FROM orders o1
    INNER JOIN orders o2 ON o1.user_id = o2.user_id 
        AND o1.order_date < o2.order_date
        AND NOT EXISTS (
            SELECT 1 FROM orders o3
            WHERE o3.user_id = o1.user_id
                AND o3.order_date > o1.order_date
                AND o3.order_date < o2.order_date
        )
) t
GROUP BY user_id
HAVING COUNT(*) >= 2  -- 至少有2次复购
ORDER BY avg_repurchase_days;

-- 4. 复购率计算（时间段维度）
SELECT 
    DATE_FORMAT(order_date, '%Y-%m') AS month,
    COUNT(DISTINCT user_id) AS total_buyers,
    COUNT(DISTINCT CASE WHEN is_repeat_buyer = 1 THEN user_id END) AS repeat_buyers,
    ROUND(COUNT(DISTINCT CASE WHEN is_repeat_buyer = 1 THEN user_id END) / COUNT(DISTINCT user_id), 4) AS repurchase_rate
FROM (
    SELECT 
        o.user_id,
        o.order_date,
        CASE WHEN EXISTS (
            SELECT 1 FROM orders o2
            WHERE o2.user_id = o.user_id AND o2.order_date < o.order_date
        ) THEN 1 ELSE 0 END AS is_repeat_buyer
    FROM orders o
) t
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY month;

-- 5. 高价值复购用户识别（购买频次 >= 3，平均间隔 < 15天）
SELECT 
    user_id,
    order_cnt,
    avg_repurchase_days,
    total_amount,
    ROUND(total_amount / order_cnt, 2) AS avg_order_amount
FROM (
    SELECT 
        o.user_id,
        COUNT(*) AS order_cnt,
        ROUND(AVG(DATEDIFF(o2.order_date, o.order_date)), 2) AS avg_repurchase_days,
        SUM(o.total_amount) AS total_amount
    FROM orders o
    INNER JOIN orders o2 ON o.user_id = o2.user_id 
        AND o.order_date < o2.order_date
        AND NOT EXISTS (
            SELECT 1 FROM orders o3
            WHERE o3.user_id = o.user_id
                AND o3.order_date > o.order_date
                AND o3.order_date < o2.order_date
        )
    GROUP BY o.user_id
    HAVING COUNT(*) >= 2
) t
WHERE avg_repurchase_days < 15
ORDER BY order_cnt DESC, avg_repurchase_days
LIMIT 20;
