
-- Clinic Management System Queries
-- Candidate: Adarsh

-- 1. Find revenue from each sales channel in a given year (Example: 2021)

SELECT
    sales_channel,
    SUM(amount) AS total_revenue
FROM clinic_sales
WHERE YEAR(datetime) = 2021
GROUP BY sales_channel;


-- 2. Find top 10 most valuable customers for a given year

SELECT
    uid,
    SUM(amount) AS total_spent
FROM clinic_sales
WHERE YEAR(datetime) = 2021
GROUP BY uid
ORDER BY total_spent DESC
LIMIT 10;


-- 3. Find month-wise revenue, expense, profit, and status


WITH monthly_revenue AS (
    SELECT
        MONTH(datetime) AS month_no,
        SUM(amount) AS revenue
    FROM clinic_sales
    WHERE YEAR(datetime) = 2021
    GROUP BY MONTH(datetime)
),

monthly_expense AS (
    SELECT
        MONTH(datetime) AS month_no,
        SUM(amount) AS expense
    FROM expenses
    WHERE YEAR(datetime) = 2021
    GROUP BY MONTH(datetime)
)

SELECT
    r.month_no,
    r.revenue,
    e.expense,
    (r.revenue - e.expense) AS profit,
    CASE
        WHEN (r.revenue - e.expense) > 0 THEN 'Profitable'
        ELSE 'Not Profitable'
    END AS status
FROM monthly_revenue r
JOIN monthly_expense e
ON r.month_no = e.month_no;


-- 4. For each city find most profitable clinic for a given month (Example: Oct 2021)


WITH clinic_profit AS (
    SELECT
        c.city,
        cs.cid,
        SUM(cs.amount) - IFNULL(SUM(e.amount), 0) AS profit,
        RANK() OVER (
            PARTITION BY c.city
            ORDER BY SUM(cs.amount) - IFNULL(SUM(e.amount), 0) DESC
        ) AS rank_no
    FROM clinic_sales cs
    JOIN clinics c
        ON cs.cid = c.cid
    LEFT JOIN expenses e
        ON cs.cid = e.cid
        AND MONTH(cs.datetime) = MONTH(e.datetime)
        AND YEAR(cs.datetime) = YEAR(e.datetime)
    WHERE MONTH(cs.datetime) = 10
      AND YEAR(cs.datetime) = 2021
    GROUP BY c.city, cs.cid
)

SELECT *
FROM clinic_profit
WHERE rank_no = 1;


-- 5. For each state find second least profitable clinic for a given month (Example: Oct 2021)

WITH clinic_profit_state AS (
    SELECT
        c.state,
        cs.cid,
        SUM(cs.amount) - IFNULL(SUM(e.amount), 0) AS profit,
        RANK() OVER (
            PARTITION BY c.state
            ORDER BY SUM(cs.amount) - IFNULL(SUM(e.amount), 0) ASC
        ) AS rank_no
    FROM clinic_sales cs
    JOIN clinics c
        ON cs.cid = c.cid
    LEFT JOIN expenses e
        ON cs.cid = e.cid
        AND MONTH(cs.datetime) = MONTH(e.datetime)
        AND YEAR(cs.datetime) = YEAR(e.datetime)
    WHERE MONTH(cs.datetime) = 10
      AND YEAR(cs.datetime) = 2021
    GROUP BY c.state, cs.cid
)

SELECT *
FROM clinic_profit_state
WHERE rank_no = 2;