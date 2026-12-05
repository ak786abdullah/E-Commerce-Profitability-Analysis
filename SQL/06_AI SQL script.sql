-- what is the Net profit margin for Electronics and for Books ?
SELECT
    primary_category,
    ROUND(SUM(profit) / NULLIF(SUM(net_revenue), 0) * 100, 2) AS net_margin_pct
FROM orders
WHERE primary_category IN ('Electronics', 'Books')
GROUP BY primary_category;

-- what is The margin gap between them
SELECT
    ROUND(electronics_margin, 2) AS electronics_net_margin_pct,
    ROUND(books_margin, 2) AS books_net_margin_pct,
    ROUND(electronics_margin - books_margin, 2) AS margin_gap_pct_points
FROM (
    SELECT
        SUM(CASE WHEN primary_category = 'Electronics' THEN profit END)
            / NULLIF(SUM(CASE WHEN primary_category = 'Electronics' THEN net_revenue END), 0) * 100 AS electronics_margin,
        SUM(CASE WHEN primary_category = 'Books' THEN profit END)
            / NULLIF(SUM(CASE WHEN primary_category = 'Books' THEN net_revenue END), 0) * 100 AS books_margin
    FROM orders
    WHERE primary_category IN ('Electronics', 'Books')
) AS category_margins;

-- what is the total net Profit after discounts and returns
SELECT
    ROUND(SUM(profit), 2) AS total_net_profit
FROM orders; 

-- what is Net profit per order for  website vs Marketplace 
SELECT
    channel,
    COUNT(order_id) AS total_orders,
    ROUND(SUM(profit), 2) AS total_net_profit,
    ROUND(SUM(profit) / NULLIF(COUNT(order_id), 0), 2) AS net_profit_per_order
FROM orders
WHERE channel IN ('Website', 'Marketplace')
GROUP BY channel;

--  how much total revenue was lost to returns ?
SELECT
    COUNT(order_id) AS returned_orders,
    ROUND(SUM(gross_revenue), 2) AS lost_gross_revenue,
    ROUND(SUM(gross_revenue - discount_amount), 2) AS lost_revenue_after_discount
FROM orders
WHERE returned = 1 ;  -- assumes 1 = returned; use 'Yes' if the column stores text

-- which channel has the highest profit per order ?
SELECT
    channel,
    COUNT(order_id) AS total_orders,
    ROUND(SUM(profit) / NULLIF(COUNT(order_id), 0), 2) AS net_profit_per_order
FROM orders
GROUP BY channel
ORDER BY SUM(profit) / NULLIF(COUNT(order_id), 0) DESC
LIMIT 1;

-- which cost cousing the difference between Electronics and books
WITH totals AS (
    SELECT
        primary_category,
        SUM(net_revenue) AS net_revenue,
        SUM(product_cost) AS product_cost,
        SUM(shiping_cost) AS shiping_cost,
        SUM(platform_fee) AS platform_fee,
        SUM(transaction_fee) AS transaction_fee
    FROM orders
    WHERE primary_category IN ('Electronics', 'Books')
    GROUP BY primary_category
),
cost_shares AS (
    SELECT primary_category, 'product_cost' AS cost_type,
           product_cost / NULLIF(net_revenue, 0) * 100 AS cost_pct
    FROM totals
    UNION ALL
    SELECT primary_category, 'shiping_cost',
           shiping_cost / NULLIF(net_revenue, 0) * 100
    FROM totals
    UNION ALL
    SELECT primary_category, 'platform_fee',
           platform_fee / NULLIF(net_revenue, 0) * 100
    FROM totals
    UNION ALL
    SELECT primary_category, 'transaction_fee',
           transaction_fee / NULLIF(net_revenue, 0) * 100
    FROM totals
)
SELECT
    cost_type,
    ROUND(MAX(CASE WHEN primary_category = 'Electronics' THEN cost_pct END), 2) AS electronics_pct_of_net_revenue,
    ROUND(MAX(CASE WHEN primary_category = 'Books' THEN cost_pct END), 2) AS books_pct_of_net_revenue,
    ROUND(MAX(CASE WHEN primary_category = 'Electronics' THEN cost_pct END)
        - MAX(CASE WHEN primary_category = 'Books' THEN cost_pct END), 2) AS gap_pct_points
FROM cost_shares
GROUP BY cost_type
ORDER BY ABS(MAX(CASE WHEN primary_category = 'Electronics' THEN cost_pct END)
           - MAX(CASE WHEN primary_category = 'Books' THEN cost_pct END)) DESC;
           
-- what is the return rate percentage for Electronics ?
SELECT
    primary_category,
    COUNT(order_id) AS total_orders,
    SUM(returned = 'Yes') AS returned_orders,
    ROUND(SUM(returned = 'Yes') / NULLIF(COUNT(order_id), 0) * 100, 2) AS return_rate_pct
FROM orders
WHERE primary_category = 'Electronics'
GROUP BY primary_category;

-- what is the total_costs
SELECT
    ROUND(SUM(total_costs), 2) AS total_costs
FROM orders;

-- what is total number of orders
SELECT
    COUNT(order_id) AS total_orders
FROM orders;