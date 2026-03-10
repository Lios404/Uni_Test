-- question 1
SELECT
    DATE_TRUNC('month', TO_DATE(Date_Order, 'DD.Mon.YYYY')) AS order_month,
    COUNT(DISTINCT Client_ID) AS unique_clients,
    COUNT(Order_ID) AS total_orders
FROM "ORDER"
GROUP BY order_month
ORDER BY order_month;

-- question 2
SELECT Client_ID
FROM "ORDER"
WHERE EXTRACT(YEAR FROM TO_DATE(Date_Order, 'DD.Mon.YYYY')) =
      EXTRACT(YEAR FROM CURRENT_DATE)
GROUP BY Client_ID
HAVING COUNT(Order_ID) > 10;

-- question 3
WITH target_clients AS (
    SELECT Client_ID
    FROM "ORDER"
    WHERE EXTRACT(YEAR FROM TO_DATE(Date_Order, 'DD.Mon.YYYY')) =
          EXTRACT(YEAR FROM CURRENT_DATE)
    GROUP BY Client_ID
    HAVING COUNT(*) > 10
),
ranked_orders AS (
    SELECT
        o.Client_ID,
        o.Date_Order,
        o.Good_Type,
        REPLACE(o.Good_Amount,'.','')::NUMERIC AS Good_Amount,
        ROW_NUMBER() OVER(
            PARTITION BY o.Client_ID
            ORDER BY TO_DATE(o.Date_Order,'DD.Mon.YYYY') ASC
        ) AS rn_first,
        ROW_NUMBER() OVER(
            PARTITION BY o.Client_ID
            ORDER BY TO_DATE(o.Date_Order,'DD.Mon.YYYY') DESC
        ) AS rn_last
    FROM "ORDER" o
    JOIN target_clients t
    ON o.Client_ID = t.Client_ID
)

SELECT
    Client_ID,
    Date_Order,
    Good_Type,
    Good_Amount,
    CASE
        WHEN rn_first = 1 THEN 'First Order'
        WHEN rn_last = 2 THEN 'Second Last Order'
    END AS order_type
FROM ranked_orders
WHERE rn_first = 1 OR rn_last = 2;

-- question 4
SELECT
    COUNT(o.Order_ID) AS delivered_orders,
    SUM(REPLACE(o.Good_Amount,'.','')::NUMERIC) AS total_amount
FROM ORDER_DELIVERY od
JOIN "ORDER" o
ON o.Order_ID = od.Order_ID
WHERE TO_DATE(od.Date_Delivery,'DD.Mon.YYYY') >= '2019-09-01'
AND TO_DATE(od.Date_Delivery,'DD.Mon.YYYY') < '2019-10-01';

-- question 5 in notion
