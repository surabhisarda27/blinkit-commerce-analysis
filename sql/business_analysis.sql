USE blinkit_db;
-- ----------------------------------------------------------------------------
-- 1. EXECUTIVE KPI SUMMARY
-- Business Question: What are the overall sales, average transaction value, total items sold, and average customer rating?
-- ----------------------------------------------------------------------------
SELECT 
    COUNT(*) AS total_items,
    ROUND(SUM(sales), 2) AS total_revenue,
    ROUND(AVG(sales), 2) AS avg_sales_per_item,
    ROUND(AVG(rating), 2) AS avg_customer_rating
FROM blinkit_sales;

-- ----------------------------------------------------------------------------
-- 2. CATEGORY REVENUE & SHARE OF TOTAL (Window Function)
-- Business Question: Which product categories drive the largest share of revenue?
-- ----------------------------------------------------------------------------
SELECT 
    item_type,
    COUNT(*) AS item_count,
    ROUND(SUM(sales), 2) AS total_revenue,
    ROUND(SUM(sales) * 100.0 / SUM(SUM(sales)) OVER(), 2) AS revenue_share_pct,
    ROUND(AVG(rating), 2) AS avg_rating
FROM blinkit_sales
GROUP BY item_type
ORDER BY total_revenue DESC;

-- ----------------------------------------------------------------------------
-- 3. FAT CONTENT PERFORMANCE BY CITY TIER (Conditional Aggregation / Pivot)
-- Business Question: How do Low Fat vs. Regular sales compare across Tier 1-3?
-- ----------------------------------------------------------------------------
SELECT 
    outlet_location_type AS city_tier,
    ROUND(SUM(CASE WHEN item_fat_content = 'Low Fat' THEN sales ELSE 0 END), 2) AS low_fat_sales,
    ROUND(SUM(CASE WHEN item_fat_content = 'Regular' THEN sales ELSE 0 END), 2) AS regular_sales,
    ROUND(SUM(sales), 2) AS total_tier_sales
FROM blinkit_sales
GROUP BY outlet_location_type
ORDER BY total_tier_sales DESC;

-- ----------------------------------------------------------------------------
-- 4. TOP 3 CATEGORIES PER OUTLET TYPE (CTE + DENSE_RANK)
-- Business Question: What are the top 3 revenue-generating categories inside each store format?
-- ----------------------------------------------------------------------------
WITH RankedCategories AS (
    SELECT 
        outlet_type,
        item_type,
        ROUND(SUM(sales), 2) AS total_revenue,
        DENSE_RANK() OVER(PARTITION BY outlet_type ORDER BY SUM(sales) DESC) AS category_rank
    FROM blinkit_sales
    GROUP BY outlet_type, item_type
)
SELECT 
    outlet_type,
    category_rank,
    item_type,
    total_revenue
FROM RankedCategories
WHERE category_rank <= 3
ORDER BY outlet_type, category_rank;

-- ----------------------------------------------------------------------------
-- 5. DATA QUALITY AUDIT: ZERO-VISIBILITY ITEMS
-- Business Question: How many items have 0.00 visibility, and how much revenue are they generating?
-- ----------------------------------------------------------------------------
SELECT 
    outlet_type,
    COUNT(*) AS zero_visibility_items,
    ROUND(SUM(sales), 2) AS revenue_from_zero_vis_items,
    ROUND(AVG(rating), 2) AS avg_rating
FROM blinkit_sales
WHERE item_visibility = 0
GROUP BY outlet_type
ORDER BY zero_visibility_items DESC;
