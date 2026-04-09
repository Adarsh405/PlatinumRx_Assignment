
-- Hotel Management System Queries

-- 1. For every user in the system, get the user_id and last booked room_no

SELECT user_id, room_no
FROM (
    SELECT 
        user_id,
        room_no,
        booking_date,
        ROW_NUMBER() OVER (
            PARTITION BY user_id
            ORDER BY booking_date DESC
        ) AS rn
    FROM bookings
) t
WHERE rn = 1;

-- 2. Get booking_id and total billing amount of every booking created in November 2021

SELECT 
    bc.booking_id,
    SUM(bc.item_quantity * i.item_rate) AS total_billing_amount
FROM booking_commercials bc
JOIN items i
ON bc.item_id = i.item_id
WHERE YEAR(bc.bill_date) = 2021
AND MONTH(bc.bill_date) = 11
GROUP BY bc.booking_id;


-- 3. Get bill_id and bill amount of all bills raised in October 2021 having amount > 1000


SELECT 
    bc.bill_id,
    SUM(bc.item_quantity * i.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items i
ON bc.item_id = i.item_id
WHERE YEAR(bc.bill_date) = 2021
AND MONTH(bc.bill_date) = 10
GROUP BY bc.bill_id
HAVING bill_amount > 1000;


-- 4. Determine most ordered and least ordered item of each month in year 2021


WITH monthly_items AS (
    SELECT
        MONTH(bill_date) AS month_no,
        item_id,
        SUM(item_quantity) AS total_qty,
        RANK() OVER (
            PARTITION BY MONTH(bill_date)
            ORDER BY SUM(item_quantity) DESC
        ) AS most_rank,
        RANK() OVER (
            PARTITION BY MONTH(bill_date)
            ORDER BY SUM(item_quantity) ASC
        ) AS least_rank
    FROM booking_commercials
    WHERE YEAR(bill_date) = 2021
    GROUP BY MONTH(bill_date), item_id
)

SELECT *
FROM monthly_items
WHERE most_rank = 1 OR least_rank = 1;


-- 5. Find customers with second highest bill value of each month in year 2021

WITH monthly_customer_bills AS (
    SELECT
        MONTH(bc.bill_date) AS month_no,
        b.user_id,
        SUM(bc.item_quantity * i.item_rate) AS total_bill,
        RANK() OVER (
            PARTITION BY MONTH(bc.bill_date)
            ORDER BY SUM(bc.item_quantity * i.item_rate) DESC
        ) AS bill_rank
    FROM booking_commercials bc
    JOIN bookings b
        ON bc.booking_id = b.booking_id
    JOIN items i
        ON bc.item_id = i.item_id
    WHERE YEAR(bc.bill_date) = 2021
    GROUP BY MONTH(bc.bill_date), b.user_id
)

SELECT *
FROM monthly_customer_bills
WHERE bill_rank = 2;