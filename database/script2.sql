-- Views, Triggers, Stored Procedures
USE restaurant_db;

-- VIEWS

-- View 1: Daily reservations for today (used by staff dashboard)
-- Filter by restaurant_id at query time: WHERE restaurant_id = ?
CREATE OR REPLACE VIEW daily_reservations AS
SELECT
    r.reservation_id,
    rt.restaurant_id,
    c.name                                              AS customer_name,
    c.phone                                             AS customer_phone,
    rt.table_number,
    rt.capacity,
    r.reservation_date,
    TIME_FORMAT(r.reservation_time, '%h:%i %p')         AS reservation_time,
    r.party_size,
    UPPER(r.status)                                     AS status,
    COALESCE(r.special_requests, '—')                  AS special_requests
FROM Reservations r
JOIN Customers         c  ON r.customer_id = c.customer_id
JOIN Restaurant_Tables rt ON r.table_id    = rt.table_id
WHERE r.reservation_date = CURDATE();

-- View 2: Full menu with restaurant name (used by customer menu page)
CREATE OR REPLACE VIEW full_menu AS
SELECT
    mc.item_id,
    rest.restaurant_id,
    rest.name         AS restaurant_name,
    mc.name           AS item_name,
    mc.description,
    mc.category,
    rm.price,
    rm.is_available,
    rm.restaurant_menu_id
FROM Restaurant_Menu rm
JOIN Menu_Catalog  mc   ON rm.item_id       = mc.item_id
JOIN Restaurants   rest ON rm.restaurant_id = rest.restaurant_id;

-- View 3: Customer order history
CREATE OR REPLACE VIEW customer_order_history AS
SELECT
    o.order_id,
    o.customer_id,
    c.name                                                        AS customer_name,
    rest.name                                                     AS restaurant_name,
    GROUP_CONCAT(CONCAT(mc.name, ' x', oi.quantity) SEPARATOR ', ') AS items_ordered,
    SUM(oi.quantity)                                              AS total_items,
    o.total_amount,
    UPPER(o.status)                                               AS status,
    DATE_FORMAT(o.order_time, '%d %b %Y %h:%i %p')               AS order_time
FROM Orders o
JOIN Customers    c    ON o.customer_id    = c.customer_id
JOIN Restaurants  rest ON o.restaurant_id  = rest.restaurant_id
JOIN Order_Items  oi   ON o.order_id       = oi.order_id
JOIN Menu_Catalog mc   ON oi.item_id       = mc.item_id
GROUP BY o.order_id, o.customer_id, c.name, rest.name,
         o.total_amount, o.status, o.order_time;

-- TRIGGERS

DELIMITER $$

-- Trigger 1: When a reservation is inserted with status 'confirmed',
--            mark the table as reserved.
CREATE TRIGGER trg_after_reservation_insert
AFTER INSERT ON Reservations
FOR EACH ROW
BEGIN
    IF NEW.status = 'confirmed' THEN
        UPDATE Restaurant_Tables
        SET    status = 'reserved'
        WHERE  table_id = NEW.table_id;
    END IF;
END$$

-- Trigger 2: When a reservation status changes:
--   pending  - confirmed  : mark table reserved
--   any      - cancelled / completed / no_show : free the table
CREATE TRIGGER trg_after_reservation_update
AFTER UPDATE ON Reservations
FOR EACH ROW
BEGIN
    -- Free the table when the reservation ends or is abandoned
    IF NEW.status IN ('cancelled', 'completed', 'no_show')
       AND OLD.status NOT IN ('cancelled', 'completed', 'no_show') THEN
        UPDATE Restaurant_Tables
        SET    status = 'available'
        WHERE  table_id = NEW.table_id;
    END IF;

    -- Reserve the table when a pending reservation is confirmed
    IF NEW.status = 'confirmed' AND OLD.status = 'pending' THEN
        UPDATE Restaurant_Tables
        SET    status = 'reserved'
        WHERE  table_id = NEW.table_id;
    END IF;
END$$

-- Trigger 3: Auto-update order total when an order_item is INSERTED
CREATE TRIGGER trg_update_order_total_insert
AFTER INSERT ON Order_Items
FOR EACH ROW
BEGIN
    UPDATE Orders
    SET total_amount = (
        SELECT ROUND(SUM(quantity * unit_price), 2)
        FROM   Order_Items
        WHERE  order_id = NEW.order_id
    )
    WHERE order_id = NEW.order_id;
END$$

-- Trigger 4: Auto-update order total when an order_item is DELETED
CREATE TRIGGER trg_update_order_total_delete
AFTER DELETE ON Order_Items
FOR EACH ROW
BEGIN
    UPDATE Orders
    SET total_amount = COALESCE((
        SELECT ROUND(SUM(quantity * unit_price), 2)
        FROM   Order_Items
        WHERE  order_id = OLD.order_id
    ), 0.00)
    WHERE order_id = OLD.order_id;
END$$

-- STORED PROCEDURES

-- CUSTOMER ROLE: Place a full order (supports reservations AND walk-ins)
--
-- Parameters:
--   p_customer_id    : ID of the ordering customer
--   p_reservation_id : reservation ID, or NULL for a walk-in
--   p_restaurant_id  : restaurant where the order is placed
--                      (required for walk-ins; ignored when a
--                       reservation is provided — derived from it)
--   p_items          : JSON array, e.g.
--                      '[{"item_id":1,"quantity":2}, ...]'

CREATE PROCEDURE PlaceOrder(
    IN p_customer_id    INT,
    IN p_reservation_id INT,
    IN p_restaurant_id  INT,
    IN p_items          JSON
)
BEGIN
    DECLARE v_order_id    INT;
    DECLARE v_price       DECIMAL(8,2);
    DECLARE v_item_id     INT;
    DECLARE v_qty         INT;
    DECLARE v_idx         INT DEFAULT 0;
    DECLARE v_count       INT;
    DECLARE v_rest_id     INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- Resolve the restaurant: prefer the reservation's restaurant,
    -- fall back to the explicitly supplied p_restaurant_id (walk-ins).
    IF p_reservation_id IS NOT NULL THEN
        SELECT rt.restaurant_id
        INTO   v_rest_id
        FROM   Reservations r
        JOIN   Restaurant_Tables rt ON r.table_id = rt.table_id
        WHERE  r.reservation_id = p_reservation_id;
    ELSE
        SET v_rest_id = p_restaurant_id;
    END IF;

    IF v_rest_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot determine restaurant for this order';
    END IF;

    INSERT INTO Orders (customer_id, reservation_id, restaurant_id, status, total_amount)
    VALUES (p_customer_id, p_reservation_id, v_rest_id, 'placed', 0.00);

    SET v_order_id = LAST_INSERT_ID();
    SET v_count    = JSON_LENGTH(p_items);

    WHILE v_idx < v_count DO
        SET v_item_id = JSON_UNQUOTE(
            JSON_EXTRACT(p_items, CONCAT('$[', v_idx, '].item_id')));
        SET v_qty = JSON_UNQUOTE(
            JSON_EXTRACT(p_items, CONCAT('$[', v_idx, '].quantity')));

        -- Fetch the price for this item at the resolved restaurant
        SELECT rm.price INTO v_price
        FROM   Restaurant_Menu rm
        WHERE  rm.item_id       = v_item_id
          AND  rm.restaurant_id = v_rest_id
          AND  rm.is_available  = 1;

        IF v_price IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Item not available at this restaurant';
        END IF;

        INSERT INTO Order_Items (order_id, item_id, quantity, unit_price)
        VALUES (v_order_id, v_item_id, v_qty, v_price);

        SET v_idx = v_idx + 1;
    END WHILE;

    COMMIT;

    SELECT v_order_id AS new_order_id;
END$$

-- STAFF ROLE: Confirm, cancel, or otherwise update a reservation
-- Verifies that the acting staff member belongs to the same
-- restaurant as the reservation.

CREATE PROCEDURE UpdateReservationStatus(
    IN p_reservation_id INT,
    IN p_new_status     VARCHAR(20),
    IN p_staff_id       INT
)
BEGIN
    DECLARE v_table_id    INT;
    DECLARE v_rest_id     INT;
    DECLARE v_rows        INT;   

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT r.table_id, rt.restaurant_id
    INTO   v_table_id, v_rest_id
    FROM   Reservations r
    JOIN   Restaurant_Tables rt ON r.table_id = rt.table_id
    WHERE  r.reservation_id = p_reservation_id;

    -- Verify that the staff member belongs to this restaurant
    IF NOT EXISTS (
        SELECT 1 FROM Staff
        WHERE  staff_id = p_staff_id
          AND  restaurant_id = v_rest_id
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Unauthorized: staff does not belong to this restaurant';
    END IF;

    UPDATE Reservations
    SET    status = p_new_status
    WHERE  reservation_id = p_reservation_id;

    SET v_rows = ROW_COUNT();   

    COMMIT;

    SELECT v_rows AS rows_affected;   
END$$

-- ADMIN ROLE: Full analytics report for a restaurant
--   Result set 1 : reservation counts by status
--   Result set 2 : revenue summary
--   Result set 3 : top-5 menu items by quantity sold

CREATE PROCEDURE GetRestaurantReport(
    IN p_restaurant_id INT
)
BEGIN
    -- 1) Total reservations by status
    SELECT r.status, COUNT(*) AS total_count
    FROM   Reservations r
    JOIN   Restaurant_Tables rt ON r.table_id = rt.table_id
    WHERE  rt.restaurant_id = p_restaurant_id
    GROUP  BY r.status;

    -- 2) Revenue summary 
    SELECT
        COUNT(DISTINCT o.order_id)     AS total_orders,
        ROUND(SUM(o.total_amount), 2)  AS total_revenue,
        ROUND(AVG(o.total_amount), 2)  AS avg_order_value
    FROM   Orders o
    WHERE  o.restaurant_id = p_restaurant_id
      AND  o.status != 'cancelled';

    -- 3) Top 5 menu items by quantity sold
    SELECT
        mc.name,
        SUM(oi.quantity)                              AS total_sold,
        ROUND(SUM(oi.quantity * oi.unit_price), 2)   AS revenue
    FROM   Order_Items oi
    JOIN   Menu_Catalog mc ON oi.item_id  = mc.item_id
    JOIN   Orders o        ON oi.order_id = o.order_id
    WHERE  o.restaurant_id = p_restaurant_id
      AND  o.status       != 'cancelled'
    GROUP  BY mc.item_id, mc.name
    ORDER  BY total_sold DESC
    LIMIT  5;
END$$

DELIMITER ;
