-- Queries

USE restaurant_db;

-- Disable safe mode
SET SQL_SAFE_UPDATES = 0;

-- A) CUSTOMER QUERIES

-- Q1: Find available tables at restaurant 1 (Aurora Bay) with capacity >= 2
--     on 2025-05-10 around 19:00 (±90 min conflict window).
SELECT rt.table_id, rt.table_number, rt.capacity, rt.location,
       res.name AS restaurant_name
FROM Restaurant_Tables rt
JOIN Restaurants res ON rt.restaurant_id = res.restaurant_id
WHERE rt.restaurant_id = 1
  AND rt.capacity >= 2
  AND rt.table_id NOT IN (
      SELECT table_id FROM Reservations
      WHERE reservation_date = '2025-05-10'
        AND status NOT IN ('cancelled', 'completed', 'no_show')
        AND ABS(TIMESTAMPDIFF(MINUTE, reservation_time, '19:00:00')) < 90
  );

-- Q2: View all reservations for customer 1 (Sara Ahmed).
SELECT
    r.reservation_id,
    DATE_FORMAT(r.reservation_date, '%D %M %Y')  AS formatted_date,
    TIME_FORMAT(r.reservation_time, '%h:%i %p')  AS formatted_time,
    rt.table_number,
    rt.capacity,
    r.party_size,
    UPPER(r.status)                               AS status,
    COALESCE(NULLIF(r.special_requests, ''), 'None') AS special_requests
FROM Reservations r
JOIN Restaurant_Tables rt ON r.table_id = rt.table_id
WHERE r.customer_id = 1
ORDER BY r.reservation_date DESC;

-- Q3: View full order history for customer 1 (Sara Ahmed).
SELECT
    o.order_id,
    DATE_FORMAT(COALESCE(o.order_time, r.reservation_date), '%d %b %Y') AS order_date,
    GROUP_CONCAT(CONCAT(mc.name, ' x', oi.quantity) SEPARATOR ' | ')    AS items,
    ROUND(o.total_amount, 2)                                             AS total,
    UPPER(o.status)                                                      AS status
FROM Orders o
LEFT JOIN Reservations r ON o.reservation_id = r.reservation_id
JOIN Order_Items oi      ON o.order_id  = oi.order_id
JOIN Menu_Catalog mc     ON oi.item_id  = mc.item_id
WHERE o.customer_id = 1
GROUP BY o.order_id
ORDER BY order_date DESC;

-- Q4: Customer cancels their own pending/confirmed reservation.
--     Uses R27 (Hina Malik, customer_id=3, status='pending', AB T5, May 06 evening).
UPDATE Reservations
SET status = 'cancelled'
WHERE reservation_id = 27        -- R27: Hina Malik, pending, AB T5, May 06 evening
  AND customer_id    = 3         -- Hina Malik  
  AND status NOT IN ('cancelled', 'completed', 'no_show');

-- B) STAFF QUERIES

-- Q5: Today's full reservation list for restaurant 1 staff dashboard.
SELECT
    r.reservation_id,
    c.name                                        AS customer_name,
    c.phone                                       AS customer_phone,
    rt.table_number,
    TIME_FORMAT(r.reservation_time, '%h:%i %p')  AS time_slot,
    r.party_size,
    UPPER(r.status)                               AS status,
    COALESCE(NULLIF(r.special_requests, ''), '—') AS notes
FROM Reservations r
JOIN Customers c          ON r.customer_id = c.customer_id
JOIN Restaurant_Tables rt ON r.table_id    = rt.table_id
WHERE rt.restaurant_id = 1
  AND r.reservation_date = CURDATE()
ORDER BY r.reservation_time;

-- Q6: Menu performance report for restaurant 1 — items sold with revenue.
--     o.restaurant_id = 1 prevents shared items (e.g. Crispy Chicken Bites)
--     from being inflated by Ember District orders.
SELECT
    mc.name,
    mc.category,
    rm.price,
    SUM(oi.quantity)                              AS total_sold,
    ROUND(SUM(oi.quantity * oi.unit_price), 2)   AS revenue
FROM Menu_Catalog mc
JOIN Restaurant_Menu rm
    ON mc.item_id = rm.item_id
   AND rm.restaurant_id = 1
JOIN Order_Items oi ON mc.item_id  = oi.item_id
JOIN Orders o       ON oi.order_id = o.order_id
WHERE o.status != 'cancelled'
  AND o.restaurant_id = 1
GROUP BY mc.item_id, mc.name, mc.category, rm.price
HAVING total_sold > 0
ORDER BY total_sold DESC;

-- Q7: Advance an order from 'placed' → 'preparing'.
--     Uses O20 (Zara, ED R18, currently 'placed').
UPDATE Orders
SET status = 'preparing'
WHERE order_id = 20;   -- O20: Zara, ED, currently 'placed'  

-- Q8: Re-enable an unavailable menu item.
--     item_id 20 (Strawberry Milkshake) is unavailable at AB (is_available = 0).
UPDATE Restaurant_Menu
SET is_available = 1
WHERE restaurant_id = 1
  AND item_id = 20;

-- Q9: Update a menu item's description and price.
UPDATE Menu_Catalog
SET description = 'Updated description'
WHERE item_id = 1;

UPDATE Restaurant_Menu
SET price = 480.00
WHERE item_id = 1 AND restaurant_id = 1;

-- Q10: Toggle availability of item_id 8 (Beef Burger Deluxe) at ED.
UPDATE Restaurant_Menu
SET is_available = 1 - is_available
WHERE item_id = 8 AND restaurant_id = 2;

-- C) ADMIN QUERIES

-- Q11: Customer lifetime value report.

SELECT
    c.customer_id,
    c.name,
    c.email,
    COALESCE(r_agg.total_reservations, 0)        AS total_reservations,
    COALESCE(o_agg.total_orders,       0)        AS total_orders,
    COALESCE(o_agg.lifetime_spend,  0.00)        AS lifetime_spend,
    COALESCE(r_agg.last_visit,     'Never')      AS last_visit
FROM Customers c
LEFT JOIN (
    SELECT
        customer_id,
        COUNT(*)              AS total_reservations,
        MAX(reservation_date) AS last_visit
    FROM Reservations
    GROUP BY customer_id
) r_agg ON c.customer_id = r_agg.customer_id
LEFT JOIN (
    SELECT
        customer_id,
        COUNT(*)                    AS total_orders,
        ROUND(SUM(total_amount), 2) AS lifetime_spend
    FROM Orders
    GROUP BY customer_id
) o_agg ON c.customer_id = o_agg.customer_id
ORDER BY lifetime_spend DESC;

-- Q12: Restaurant rating summary.
SELECT
    rest.name,
    ROUND(AVG(rv.rating), 1) AS avg_rating,
    COUNT(rv.review_id)      AS review_count,
    CASE
        WHEN AVG(rv.rating) >= 4.5 THEN 'Excellent'
        WHEN AVG(rv.rating) >= 3.5 THEN 'Good'
        WHEN AVG(rv.rating) >= 2.5 THEN 'Average'
        ELSE 'Needs Improvement'
    END AS rating_label
FROM Restaurants rest
LEFT JOIN Reviews rv ON rest.restaurant_id = rv.restaurant_id
GROUP BY rest.restaurant_id, rest.name;

-- Q13: Daily revenue breakdown for restaurant 1.
SELECT
    DATE(o.order_time)    AS order_date,
    COUNT(o.order_id)     AS total_orders,
    ROUND(SUM(o.total_amount), 2) AS daily_revenue
FROM Orders o
WHERE o.restaurant_id = 1
GROUP BY DATE(o.order_time)
ORDER BY order_date DESC;

-- Q14: Table utilisation report for restaurant 1.
SELECT
    rt.table_number,
    rt.capacity,
    COUNT(r.reservation_id) AS total_reservations
FROM Restaurant_Tables rt
LEFT JOIN Reservations r ON rt.table_id = r.table_id
WHERE rt.restaurant_id = 1
GROUP BY rt.table_id, rt.table_number, rt.capacity
ORDER BY rt.table_number;

-- Q15: Delete a specific cancelled reservation.
--      reservation_id = 42 is Hina Malik's 'cancelled' May 08 reservation.
DELETE FROM Reservations
WHERE status         = 'cancelled'
  AND reservation_id = 42;

-- STORED PROCEDURES

-- Q16: Place an order on behalf of a customer.
--      Sara Ahmed (customer 1), reservation R29 (AB T3, May 07, confirmed).
--      NULL is passed for p_restaurant_id because it is derived from the reservation.
CALL PlaceOrder(
    1,     -- p_customer_id   : Sara Ahmed  
    29,    -- p_reservation_id: R29 (Sara, AB T3, May 07, confirmed)  
    NULL,  -- p_restaurant_id : derived from reservation (AB = 1)
    '[{"item_id":1,"quantity":2},{"item_id":4,"quantity":1}]'
);

-- Q17: Staff member confirms a pending reservation.
--      R22 (ED T3, Usman Baig, pending), confirmed by Kainat Tariq (staff_id=6, ED).
CALL UpdateReservationStatus(
    22,           -- p_reservation_id : R22, ED, pending  
    'confirmed',  -- p_new_status
    6             -- p_staff_id       : Kainat Tariq (ED staff)  
);

-- Q18: Full analytics report for restaurant 1 (Aurora Bay admin).
CALL GetRestaurantReport(1);

-- Q19: Query the three views.
SELECT * FROM daily_reservations;
SELECT * FROM full_menu              WHERE restaurant_id = 1;
SELECT * FROM customer_order_history WHERE customer_id   = 1;

-- Re-enable safe mode
SET SQL_SAFE_UPDATES = 1;
