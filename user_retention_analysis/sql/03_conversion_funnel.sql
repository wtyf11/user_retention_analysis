-- =====================================================
-- 购买转化漏斗分析
-- 漏斗步骤：浏览(browse) → 加购(add_cart) → 支付(purchase)
-- =====================================================

-- 1. 整体漏斗转化率
SELECT 
    behavior_type,
    COUNT(DISTINCT user_id) AS user_cnt,
    COUNT(*) AS behavior_cnt,
    LAG(COUNT(*)) OVER (ORDER BY 
        CASE behavior_type 
            WHEN 'browse' THEN 1 
            WHEN 'add_cart' THEN 2 
            WHEN 'purchase' THEN 3 
        END
    ) AS prev_cnt,
    ROUND(COUNT(*) / LAG(COUNT(*)) OVER (ORDER BY 
        CASE behavior_type 
            WHEN 'browse' THEN 1 
            WHEN 'add_cart' THEN 2 
            WHEN 'purchase' THEN 3 
        END
    ), 4) AS conversion_rate
FROM user_behavior
WHERE behavior_type IN ('browse', 'add_cart', 'purchase')
GROUP BY behavior_type
ORDER BY 
    CASE behavior_type 
        WHEN 'browse' THEN 1 
        WHEN 'add_cart' THEN 2 
        WHEN 'purchase' THEN 3 
    END;

-- 2. 详细漏斗数据（每步转化）
SELECT 
    '浏览商品' AS step,
    COUNT(DISTINCT user_id) AS user_cnt,
    COUNT(DISTINCT product_id) AS item_cnt,
    COUNT(*) AS action_cnt,
    NULL AS conversion_rate
FROM user_behavior
WHERE behavior_type = 'browse'
UNION ALL
SELECT 
    '加入购物车',
    COUNT(DISTINCT user_id),
    COUNT(DISTINCT product_id),
    COUNT(*),
    ROUND(COUNT(*) / (SELECT COUNT(*) FROM user_behavior WHERE behavior_type = 'browse'), 4)
FROM user_behavior
WHERE behavior_type = 'add_cart'
UNION ALL
SELECT 
    '完成支付',
    COUNT(DISTINCT user_id),
    COUNT(DISTINCT product_id),
    COUNT(*),
    ROUND(COUNT(*) / (SELECT COUNT(*) FROM user_behavior WHERE behavior_type = 'add_cart'), 4)
FROM user_behavior
WHERE behavior_type = 'purchase';

-- 3. 分品类漏斗转化率
SELECT 
    category,
    SUM(CASE WHEN behavior_type = 'browse' THEN 1 ELSE 0 END) AS browse_cnt,
    SUM(CASE WHEN behavior_type = 'add_cart' THEN 1 ELSE 0 END) AS cart_cnt,
    SUM(CASE WHEN behavior_type = 'purchase' THEN 1 ELSE 0 END) AS purchase_cnt,
    ROUND(SUM(CASE WHEN behavior_type = 'add_cart' THEN 1 ELSE 0 END) / NULLIF(SUM(CASE WHEN behavior_type = 'browse' THEN 1 ELSE 0 END), 0), 4) AS browse_to_cart_rate,
    ROUND(SUM(CASE WHEN behavior_type = 'purchase' THEN 1 ELSE 0 END) / NULLIF(SUM(CASE WHEN behavior_type = 'add_cart' THEN 1 ELSE 0 END), 0), 4) AS cart_to_pay_rate,
    ROUND(SUM(CASE WHEN behavior_type = 'purchase' THEN 1 ELSE 0 END) / NULLIF(SUM(CASE WHEN behavior_type = 'browse' THEN 1 ELSE 0 END), 0), 4) AS overall_rate
FROM user_behavior
GROUP BY category
ORDER BY overall_rate DESC;

-- 4. 分城市漏斗转化率
SELECT 
    u.city,
    SUM(CASE WHEN b.behavior_type = 'browse' THEN 1 ELSE 0 END) AS browse_cnt,
    SUM(CASE WHEN b.behavior_type = 'add_cart' THEN 1 ELSE 0 END) AS cart_cnt,
    SUM(CASE WHEN b.behavior_type = 'purchase' THEN 1 ELSE 0 END) AS purchase_cnt,
    ROUND(SUM(CASE WHEN b.behavior_type = 'purchase' THEN 1 ELSE 0 END) / NULLIF(SUM(CASE WHEN b.behavior_type = 'browse' THEN 1 ELSE 0 END), 0), 4) AS overall_rate
FROM user_behavior b
INNER JOIN users u ON b.user_id = u.user_id
GROUP BY u.city
ORDER BY overall_rate DESC;

-- 5. 漏斗流失用户分析（浏览但未加购的用户特征）
SELECT 
    u.city,
    u.age_group,
    COUNT(DISTINCT u.user_id) AS lost_user_cnt
FROM users u
WHERE EXISTS (
    SELECT 1 FROM user_behavior b 
    WHERE b.user_id = u.user_id AND b.behavior_type = 'browse'
)
AND NOT EXISTS (
    SELECT 1 FROM user_behavior b 
    WHERE b.user_id = u.user_id AND b.behavior_type = 'add_cart'
)
GROUP BY u.city, u.age_group
ORDER BY lost_user_cnt DESC
LIMIT 10;

-- 6. 转化时间间隔分析
SELECT 
    category,
    ROUND(AVG(time_to_cart), 2) AS avg_browse_to_cart_mins,
    ROUND(AVG(time_to_pay), 2) AS avg_cart_to_pay_mins,
    ROUND(AVG(time_to_pay), 2) AS avg_browse_to_pay_mins
FROM (
    SELECT 
        b1.user_id,
        b1.category,
        TIMESTAMPDIFF(MINUTE, b1.behavior_date, b2.behavior_date) AS time_to_cart,
        TIMESTAMPDIFF(MINUTE, b2.behavior_date, b3.behavior_date) AS time_to_pay
    FROM user_behavior b1
    INNER JOIN user_behavior b2 ON b1.user_id = b2.user_id 
        AND b1.product_id = b2.product_id 
        AND b1.behavior_type = 'browse' 
        AND b2.behavior_type = 'add_cart'
    INNER JOIN user_behavior b3 ON b2.user_id = b3.user_id 
        AND b2.product_id = b3.product_id 
        AND b3.behavior_type = 'purchase'
) t
GROUP BY category;
