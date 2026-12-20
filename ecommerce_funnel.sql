
CREATE TABLE events (
    timestamp TIMESTAMP,
    visitorid BIGINT,
    event VARCHAR(20),
    itemid BIGINT,
    transactionid DOUBLE PRECISION,
    hour INTEGER,
    day_of_week VARCHAR(15),
    date TEXT,
    time_diff INTERVAL,
    new_session BOOLEAN,
    session_number INTEGER,
    session_id VARCHAR(50)
);

SELECT COUNT(*) FROM events
SELECT * FROM events limit 10;


CREATE TABLE item_category_mapping (
    itemid BIGINT,
    categoryid BIGINT,
    parentid DOUBLE PRECISION
);

SELECT COUNT(*) FROM item_category_mapping;
SELECT *
FROM item_category_mapping
LIMIT 10;



"Q1: How many unique visitors are present at each stage of the funnel?"

SELECT
    event,
    COUNT(DISTINCT visitorid) AS unique_visitors
FROM events
GROUP BY event
ORDER BY unique_visitors DESC;

"Q2:How many unique visitors performed each event?"
SELECT
    event,
    COUNT(DISTINCT visitorid) AS unique_visitors
FROM events
GROUP BY event
ORDER BY unique_visitors DESC;


"Q3:What is the conversion rate at each funnel stage?"
WITH funnel AS (
    SELECT
        COUNT(DISTINCT visitorid) FILTER (
            WHERE event = 'view'
        ) AS viewers,
        COUNT(DISTINCT visitorid) FILTER (
            WHERE event = 'addtocart'
        ) AS cart_users,
        COUNT(DISTINCT visitorid) FILTER (
            WHERE event = 'transaction'
        ) AS buyers
    FROM events
)
SELECT
    viewers,
    cart_users,
    buyers,
    ROUND(100.0 * cart_users / NULLIF(viewers, 0), 2)
        AS view_to_cart_pct,
    ROUND(100.0 * buyers / NULLIF(cart_users, 0), 2)
        AS cart_to_purchase_pct,
    ROUND(100.0 * buyers / NULLIF(viewers, 0), 2)
        AS overall_conversion_pct
FROM funnel;



"Q4:How many visitors dropped off at each stage?"
WITH funnel AS (
    SELECT
        COUNT(DISTINCT visitorid) FILTER (
            WHERE event = 'view'
        ) AS viewers,
        COUNT(DISTINCT visitorid) FILTER (
            WHERE event = 'addtocart'
        ) AS cart_users,
        COUNT(DISTINCT visitorid) FILTER (
            WHERE event = 'transaction'
        ) AS buyers
    FROM events
)
SELECT
    viewers - cart_users AS visitors_not_adding_to_cart,
    cart_users - buyers AS cart_users_not_purchasing
FROM funnel;


"Q5:Which days have the highest number of events?"
SELECT
    day_of_week,
    COUNT(*) AS total_events,
    COUNT(DISTINCT visitorid) AS unique_visitors
FROM events
GROUP BY day_of_week
ORDER BY total_events DESC;


"Q6:Which hours have the highest activity?"
SELECT
    hour,
    COUNT(*) AS total_events,
    COUNT(DISTINCT visitorid) AS unique_visitors
FROM events
GROUP BY hour
ORDER BY total_events DESC;


"Q7: Which products receive the most views?"
SELECT
    itemid,
    COUNT(*) AS total_views,
    COUNT(DISTINCT visitorid) AS unique_viewers
FROM events
WHERE event = 'view'
GROUP BY itemid
ORDER BY total_views DESC
LIMIT 10;


"Q8:Which products are added to carts most often?"
SELECT
    itemid,
    COUNT(*) AS total_add_to_cart_events,
    COUNT(DISTINCT visitorid) AS unique_cart_users
FROM events
WHERE event = 'addtocart'
GROUP BY itemid
ORDER BY total_add_to_cart_events DESC
LIMIT 10;


"Q9:Which products have the most transaction events?"
SELECT
    itemid,
    COUNT(*) AS transaction_events,
    COUNT(DISTINCT visitorid) AS unique_buyers,
    COUNT(DISTINCT transactionid) AS unique_transactions
FROM events
WHERE event = 'transaction'
GROUP BY itemid
ORDER BY unique_transactions DESC
LIMIT 10;


"Q10:Which product categories have the most views and purchases?"
SELECT
    m.categoryid,
    COUNT(*) FILTER (WHERE e.event = 'view') AS views,
    COUNT(DISTINCT e.visitorid) FILTER (WHERE e.event = 'view') AS viewers,
    COUNT(*) FILTER (WHERE e.event = 'addtocart') AS carts,
    COUNT(*) FILTER (WHERE e.event = 'transaction') AS transactions
FROM events e
JOIN item_category_mapping m ON e.itemid = m.itemid
GROUP BY m.categoryid
ORDER BY views DESC
LIMIT 10;



"Q11:How many sessions do visitors have, and how active are they?"
SELECT
    COUNT(DISTINCT session_id) AS total_sessions,
    COUNT(DISTINCT visitorid) AS total_visitors,
    ROUND(
        COUNT(*)::NUMERIC /
        NULLIF(COUNT(DISTINCT session_id), 0), 2
    ) AS avg_events_per_session
FROM events;


"Q12:At which stage of the website funnel do the most customers drop off without making a purchase?
"
WITH funnel AS (
    SELECT
        COUNT(DISTINCT visitorid) FILTER (WHERE event = 'view') AS viewers,
        COUNT(DISTINCT visitorid) FILTER (WHERE event = 'addtocart') AS cart_users,
        COUNT(DISTINCT visitorid) FILTER (WHERE event = 'transaction') AS buyers
    FROM events
)
SELECT
    'View to Cart' AS stage,
    viewers - cart_users AS customers_dropped
FROM funnel

UNION ALL

SELECT
    'Cart to Purchase',
    cart_users - buyers
FROM funnel;
































