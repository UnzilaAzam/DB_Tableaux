-- Data
--
-- Scenario in consideration:  2025-05-06, 14:00
--   May 01–05  : past (completed / no_show)
--   May 06     : today — morning slots served, 14:00+ active/pending/confirmed
--   May 07–08  : future (confirmed / pending / one cancelled)
USE restaurant_db;

-- RESTAURANTS  (IDs: 1 = Aurora Bay, 2 = Ember District)
INSERT INTO Restaurants (name, address, phone, opening_time, closing_time) VALUES
('Aurora Bay',     '12 Luminous Tide Blvd, Coral Gate, Aurora Bay, AB 20451',  '021-1234567', '12:00:00', '23:00:00'),
('Ember District', '88 Forge Line Avenue, Sector 7, Ember District, ED 30977', '021-7654321', '12:00:00', '23:00:00');

-- CUSTOMERS  
-- password is 'password123' for all with hash '$2b$12$0dKazvp7kyOlwJ9kI2disuO.lHiTudSyspesrc43EUWUEZ6FX7hNK'
-- a new hash could be generated as per the password using hash.py and could be updated using update / set query :)

INSERT INTO Customers (name, email, phone, password_hash) VALUES
('Sara Ahmed',    'sara@mail.com',    '0300-1111111', '$2b$12$0dKazvp7kyOlwJ9kI2disuO.lHiTudSyspesrc43EUWUEZ6FX7hNK'),  -- 1
('Ali Khan',      'ali@mail.com',     '0301-2222222', '$2b$12$0dKazvp7kyOlwJ9kI2disuO.lHiTudSyspesrc43EUWUEZ6FX7hNK'),  -- 2
('Hina Malik',    'hina@mail.com',    '0302-3333333', '$2b$12$0dKazvp7kyOlwJ9kI2disuO.lHiTudSyspesrc43EUWUEZ6FX7hNK'),  -- 3
('Omar Farooq',   'omar@mail.com',    '0303-4444444', '$2b$12$0dKazvp7kyOlwJ9kI2disuO.lHiTudSyspesrc43EUWUEZ6FX7hNK'),  -- 4
('Zara Hussain',  'zara@mail.com',    '0304-5555555', '$2b$12$0dKazvp7kyOlwJ9kI2disuO.lHiTudSyspesrc43EUWUEZ6FX7hNK'),  -- 5
('Bilal Raza',    'bilal@mail.com',   '0305-6666666', '$2b$12$0dKazvp7kyOlwJ9kI2disuO.lHiTudSyspesrc43EUWUEZ6FX7hNK'),  -- 6
('Mehwish Noor',  'mehwish@mail.com', '0306-7777777', '$2b$12$0dKazvp7kyOlwJ9kI2disuO.lHiTudSyspesrc43EUWUEZ6FX7hNK'),  -- 7
('Faisal Iqbal',  'faisal@mail.com',  '0307-8888888', '$2b$12$0dKazvp7kyOlwJ9kI2disuO.lHiTudSyspesrc43EUWUEZ6FX7hNK'),  -- 8
('Sana Yousuf',   'sana@mail.com',    '0308-9999999', '$2b$12$0dKazvp7kyOlwJ9kI2disuO.lHiTudSyspesrc43EUWUEZ6FX7hNK'),  -- 9
('Kamran Shah',   'kamran@mail.com',  '0309-0000000', '$2b$12$0dKazvp7kyOlwJ9kI2disuO.lHiTudSyspesrc43EUWUEZ6FX7hNK'), -- 10
('Amna Javed',    'amna@mail.com',    '0310-1212121', '$2b$12$0dKazvp7kyOlwJ9kI2disuO.lHiTudSyspesrc43EUWUEZ6FX7hNK'), -- 11
('Usman Baig',    'usman@mail.com',   '0311-3434343', '$2b$12$0dKazvp7kyOlwJ9kI2disuO.lHiTudSyspesrc43EUWUEZ6FX7hNK'), -- 12
('Rabia Tahir',   'rabia@mail.com',   '0312-5656565', '$2b$12$0dKazvp7kyOlwJ9kI2disuO.lHiTudSyspesrc43EUWUEZ6FX7hNK'),  -- 13
('Hamza Qureshi', 'hamza@mail.com',   '0313-7878787', '$2b$12$0dKazvp7kyOlwJ9kI2disuO.lHiTudSyspesrc43EUWUEZ6FX7hNK'), -- 14
('Nida Bashir',   'nida@mail.com',    '0314-9090909', '$2b$12$0dKazvp7kyOlwJ9kI2disuO.lHiTudSyspesrc43EUWUEZ6FX7hNK'); -- 15

-- STAFF  (staff_id 1–8)
-- same password - same hash

INSERT INTO Staff (restaurant_id, name, email, password_hash, role) VALUES
(1, 'Unzila Azam',  'unzila@aurorabay.com',    '$2b$12$0dKazvp7kyOlwJ9kI2disuO.lHiTudSyspesrc43EUWUEZ6FX7hNK', 'admin'),  -- 1
(1, 'Nadia Saleem', 'nadia@aurorabay.com',      '$2b$12$0dKazvp7kyOlwJ9kI2disuO.lHiTudSyspesrc43EUWUEZ6FX7hNK', 'staff'),  -- 2
(1, 'Laiba Javed',  'laiba@aurorabay.com',      '$2b$12$0dKazvp7kyOlwJ9kI2disuO.lHiTudSyspesrc43EUWUEZ6FX7hNK', 'staff'),  -- 3
(1, 'Waleed Khan',  'waleed@aurorabay.com',     '$2b$12$0dKazvp7kyOlwJ9kI2disuO.lHiTudSyspesrc43EUWUEZ6FX7hNK', 'staff'),  -- 4
(2, 'Anamta Azam',  'anamta@emberdistrict.com', '$2b$12$0dKazvp7kyOlwJ9kI2disuO.lHiTudSyspesrc43EUWUEZ6FX7hNK', 'admin'),  -- 5
(2, 'Kainat Tariq', 'kainat@emberdistrict.com', '$2b$12$0dKazvp7kyOlwJ9kI2disuO.lHiTudSyspesrc43EUWUEZ6FX7hNK', 'staff'),  -- 6
(2, 'Areeb Azhar',  'areeb@emberdistrict.com',  '$2b$12$0dKazvp7kyOlwJ9kI2disuO.lHiTudSyspesrc43EUWUEZ6FX7hNK', 'staff'),  -- 7
(2, 'Kinza Kashif', 'kinza@emberdistrict.com',  '$2b$12$0dKazvp7kyOlwJ9kI2disuO.lHiTudSyspesrc43EUWUEZ6FX7hNK', 'staff');  -- 8

-- RESTAURANT TABLES

INSERT INTO Restaurant_Tables (restaurant_id, table_number, capacity, location, status) VALUES
-- Aurora Bay
(1, 'T1', 4, 'indoor',  'available'),   --  1
(1, 'T2', 4, 'indoor',  'available'),   --  2
(1, 'T3', 4, 'indoor',  'available'),   --  3
(1, 'T4', 4, 'indoor',  'available'),   --  4
(1, 'T5', 4, 'indoor',  'available'),   --  5
(1, 'T6', 4, 'indoor',  'available'),   --  6
(1, 'T7', 6, 'outdoor', 'available'),   --  7
(1, 'T8', 6, 'outdoor', 'available'),   --  8
-- Ember District
(2, 'T1', 2, 'bar',     'available'),   --  9
(2, 'T2', 4, 'indoor',  'available'),   -- 10
(2, 'T3', 4, 'indoor',  'available'),   -- 11
(2, 'T4', 4, 'indoor',  'available'),   -- 12
(2, 'T5', 4, 'indoor',  'available'),   -- 13
(2, 'T6', 4, 'indoor',  'available'),   -- 14
(2, 'T7', 4, 'indoor',  'available'),   -- 15
(2, 'T8', 6, 'outdoor', 'available'),   -- 16
(2, 'T9', 6, 'outdoor', 'available');   -- 17

-- MENU CATALOG  
INSERT INTO Menu_Catalog (name, description, category) VALUES
-- item_id 1
('Crispy Chicken Bites',                        'Golden fried chicken pieces with a light spice coating, served with creamy dip.',      'Starter'),
-- item_id 2
('Garlic Butter Prawns',                        'Juicy prawns sautéed in garlic butter with a hint of lemon.',                          'Starter'),
-- item_id 3
('Stuffed Mushroom Caps',                       'Mushrooms filled with cheese and herbs, baked until soft and flavorful.',              'Starter'),
-- item_id 4
('Aurora Bay Special: Lemon Herb Calamari',     'Lightly fried squid rings with a refreshing citrus herb flavor.',                     'Starter'),
-- item_id 5
('Ember District Special: Spicy Loaded Fries',  'Crispy fries topped with spicy sauce, cheese, and grilled chicken bits.',             'Starter'),
-- item_id 6
('Grilled Chicken Steak',                       'Tender chicken breast with pepper sauce, served with vegetables.',                     'Main'),
-- item_id 7
('Creamy Alfredo Pasta',                        'Rich creamy pasta with parmesan and herbs.',                                           'Main'),
-- item_id 8
('Beef Burger Deluxe',                          'Juicy beef patty with cheese, lettuce, and house sauce in a toasted bun.',             'Main'),
-- item_id 9
('Pan Seared Fish',                             'Fresh fish fillet with lemon butter sauce and herbs.',                                 'Main'),
-- item_id 10
('Chicken Stir Fry',                            'Chicken with vegetables tossed in a savory soy-based sauce.',                         'Main'),
-- item_id 11
('Aurora Bay Special: Seafood Risotto',         'Creamy rice dish with prawns, fish, and subtle coastal flavors.',                     'Main'),
-- item_id 12
('Ember District Special: Smoky BBQ Beef Ribs', 'Slow-cooked ribs glazed in rich smoky barbecue sauce.',                              'Main'),
-- item_id 13
('Chocolate Lava Cake',                         'Warm chocolate cake with a gooey molten center.',                                     'Dessert'),
-- item_id 14
('Classic Cheesecake',                          'Smooth cream cheese dessert with a biscuit base.',                                    'Dessert'),
-- item_id 15
('Vanilla Ice Cream Sundae',                    'Vanilla ice cream topped with chocolate syrup and nuts.',                             'Dessert'),
-- item_id 16
('Aurora Bay Special: Tropical Fruit Tart',     'Crisp tart filled with cream and topped with fresh fruits.',                         'Dessert'),
-- item_id 17
('Ember District Special: Dark Chocolate Brownie','Rich, dense brownie with deep chocolate flavor.',                                   'Dessert'),
-- item_id 18
('Fresh Lemonade',                              'Refreshing lemon drink with a hint of mint.',                                         'Drink'),
-- item_id 19
('Iced Coffee',                                 'Chilled coffee with milk and light sweetness.',                                       'Drink'),
-- item_id 20
('Strawberry Milkshake',                        'Creamy milkshake blended with strawberries.',                                         'Drink'),
-- item_id 21
('Aurora Bay Special: Blue Lagoon Cooler',      'Bright blue citrus drink with a tropical twist.',                                    'Drink'),
-- item_id 22
('Ember District Special: Caramel Cold Brew',   'Strong cold coffee with smooth caramel notes.',                                      'Drink');

-- RESTAURANT MENU  (per-restaurant pricing & availability)
INSERT INTO Restaurant_Menu (restaurant_id, item_id, price, is_available) VALUES
-- Starters – shared
(1,  1,  850.00, 1),   -- Crispy Chicken Bites       AB
(1,  2, 1250.00, 1),   -- Garlic Butter Prawns        AB
(1,  3,  900.00, 1),   -- Stuffed Mushroom Caps       AB
(2,  1,  850.00, 1),   -- Crispy Chicken Bites        ED
(2,  2, 1250.00, 1),   -- Garlic Butter Prawns        ED
(2,  3,  900.00, 1),   -- Stuffed Mushroom Caps       ED
-- Starters – exclusive
(1,  4, 1100.00, 1),   -- Lemon Herb Calamari         AB only
(2,  5,  950.00, 1),   -- Spicy Loaded Fries          ED only
-- Mains – shared
(1,  6, 1850.00, 1),   -- Grilled Chicken Steak       AB
(1,  7, 1650.00, 1),   -- Creamy Alfredo Pasta        AB
(1,  8, 1750.00, 1),   -- Beef Burger Deluxe          AB
(1,  9, 2100.00, 1),   -- Pan Seared Fish             AB
(1, 10, 1600.00, 1),   -- Chicken Stir Fry            AB
(2,  6, 1850.00, 1),   -- Grilled Chicken Steak       ED
(2,  7, 1650.00, 1),   -- Creamy Alfredo Pasta        ED
(2,  8, 1750.00, 1),   -- Beef Burger Deluxe          ED
(2,  9, 2100.00, 1),   -- Pan Seared Fish             ED
(2, 10, 1600.00, 1),   -- Chicken Stir Fry            ED
-- Mains – exclusive
(1, 11, 2400.00, 1),   -- Seafood Risotto             AB only
(2, 12, 2600.00, 1),   -- Smoky BBQ Beef Ribs         ED only
-- Desserts – shared
(1, 13,  850.00, 1),   -- Chocolate Lava Cake         AB
(1, 14,  900.00, 1),   -- Classic Cheesecake          AB
(1, 15,  750.00, 1),   -- Vanilla Ice Cream Sundae    AB
(2, 13,  850.00, 1),   -- Chocolate Lava Cake         ED
(2, 14,  900.00, 1),   -- Classic Cheesecake          ED
(2, 15,  750.00, 1),   -- Vanilla Ice Cream Sundae    ED
-- Desserts – exclusive
(1, 16,  950.00, 1),   -- Tropical Fruit Tart         AB only
(2, 17,  900.00, 1),   -- Dark Chocolate Brownie      ED only
-- Drinks – shared
(1, 18,  300.00, 1),   -- Fresh Lemonade              AB
(1, 19,  550.00, 1),   -- Iced Coffee                 AB
(1, 20,  650.00, 0),   -- Strawberry Milkshake        AB (unavailable)
(2, 18,  300.00, 0),   -- Fresh Lemonade              ED (unavailable)
(2, 19,  550.00, 1),   -- Iced Coffee                 ED
(2, 20,  650.00, 1),   -- Strawberry Milkshake        ED
-- Drinks – exclusive
(1, 21,  600.00, 1),   -- Blue Lagoon Cooler          AB only
(2, 22,  650.00, 1);   -- Caramel Cold Brew           ED only

-- RESERVATIONS
-- Sequential IDs assigned in insert order (reservation_id 1–42):
--   R1 –R12 : May 01–05 (past)
--   R13–R17 : May 06 morning (completed by 14:00)
--   R18–R22 : May 06 14:00–15:00 (active now)
--   R23–R27 : May 06 evening
--   R28–R35 : May 07 (future)
--   R36–R42 : May 08 (future)

INSERT INTO Reservations
    (customer_id, table_id, reservation_date, reservation_time, party_size, status, special_requests)
VALUES
-- May 01–05 (past)
( 7,  3, '2025-05-01', '12:30:00', 2, 'completed', NULL),                         -- R1
( 8, 10, '2025-05-01', '19:00:00', 4, 'completed', 'Corner table preferred'),     -- R2
( 9,  6, '2025-05-02', '13:00:00', 3, 'completed', NULL),                         -- R3
(10, 11, '2025-05-02', '20:00:00', 2, 'completed', 'Anniversary dinner'),         -- R4
(11,  1, '2025-05-03', '12:30:00', 2, 'completed', NULL),                         -- R5
(12, 16, '2025-05-03', '18:30:00', 6, 'completed', 'Birthday celebration, cake!'),-- R6
(13,  7, '2025-05-04', '14:00:00', 4, 'completed', NULL),                         -- R7
(14, 13, '2025-05-04', '20:30:00', 3, 'completed', NULL),                         -- R8
(15,  4, '2025-05-05', '13:00:00', 2, 'completed', 'Allergic to nuts'),           -- R9
( 1, 12, '2025-05-05', '19:00:00', 4, 'completed', NULL),                         -- R10
( 2,  5, '2025-05-05', '20:00:00', 3, 'completed', NULL),                         -- R11
( 3, 14, '2025-05-05', '21:00:00', 2, 'no_show',   NULL),                         -- R12: Hina no-show

-- May 06 – morning (already served before 14:00)
( 1,  2, '2025-05-06', '12:00:00', 2, 'completed', 'Window seat please'),         -- R13
( 4, 15, '2025-05-06', '12:30:00', 4, 'completed', NULL),                         -- R14
( 7,  3, '2025-05-06', '13:00:00', 2, 'completed', NULL),                         -- R15
( 8,  9, '2025-05-06', '13:00:00', 1, 'completed', NULL),                         -- R16
( 9,  1, '2025-05-06', '13:30:00', 3, 'completed', NULL),                         -- R17

-- May 06 – active / arriving now (14:00–15:00)
( 5, 16, '2025-05-06', '14:00:00', 5, 'confirmed', NULL),                         -- R18 ED T8
( 6,  7, '2025-05-06', '14:00:00', 4, 'confirmed', 'Outdoor seating'),            -- R19 AB T7
(10, 10, '2025-05-06', '14:30:00', 2, 'confirmed', 'Quiet corner please'),        -- R20 ED T2
(11,  4, '2025-05-06', '14:30:00', 4, 'confirmed', NULL),                         -- R21 AB T4
(12, 11, '2025-05-06', '15:00:00', 3, 'pending',   NULL),                         -- R22 ED T3

-- May 06 – evening
( 2, 14, '2025-05-06', '19:00:00', 4, 'confirmed', NULL),                         -- R23 ED T6
(13,  8, '2025-05-06', '19:30:00', 6, 'confirmed', 'High chairs needed x2'),      -- R24 AB T8
(14, 17, '2025-05-06', '20:00:00', 4, 'confirmed', NULL),                         -- R25 ED T9
(15,  6, '2025-05-06', '20:30:00', 2, 'confirmed', NULL),                         -- R26 AB T6
( 3,  5, '2025-05-06', '21:00:00', 3, 'pending',   'Vegetarian options needed'),  -- R27 AB T5

-- May 07 (future)
( 4, 11, '2025-05-07', '13:00:00', 4, 'confirmed', NULL),                         -- R28
( 1,  3, '2025-05-07', '13:30:00', 2, 'confirmed', 'Window seat please'),         -- R29
( 5, 17, '2025-05-07', '14:00:00', 5, 'confirmed', NULL),                         -- R30
( 9,  7, '2025-05-07', '19:00:00', 4, 'confirmed', NULL),                         -- R31
(10, 13, '2025-05-07', '19:30:00', 3, 'confirmed', 'Celebrating promotion!'),     -- R32
( 6,  2, '2025-05-07', '20:00:00', 2, 'confirmed', NULL),                         -- R33
(11, 16, '2025-05-07', '20:30:00', 6, 'pending',   'Large group, may add more'),  -- R34
(12,  4, '2025-05-07', '21:00:00', 2, 'confirmed', NULL),                         -- R35

-- May 08 (future)
( 7,  6, '2025-05-08', '12:30:00', 2, 'confirmed', NULL),                         -- R36
( 8, 14, '2025-05-08', '13:00:00', 4, 'confirmed', NULL),                         -- R37
(13,  8, '2025-05-08', '14:00:00', 5, 'confirmed', 'Outdoor preferred'),          -- R38
(14, 12, '2025-05-08', '19:00:00', 4, 'confirmed', NULL),                         -- R39
(15,  5, '2025-05-08', '19:30:00', 2, 'confirmed', 'Allergic to nuts'),           -- R40
( 2, 10, '2025-05-08', '20:00:00', 3, 'confirmed', NULL),                         -- R41
( 3,  1, '2025-05-08', '20:30:00', 2, 'cancelled', NULL);                         -- R42

-- ORDERS
-- Order-ID (sequential):
--   O1 –O11 : past reservation orders (R1–R11)
--   O12–O13 : walk-in orders (no reservation)
--   O14–O18 : today morning reservation orders (R13–R17)
--   O19     : today walk-in (Bilal, AB)
--   O20–O22 : today active reservation orders (R18–R20)
--   O23–O24 : today evening pre-placed (R23, R24)

INSERT INTO Orders (reservation_id, customer_id, restaurant_id, order_time, status, total_amount) VALUES
-- Past orders (May 01–05) — explicit order_time matches reservation scenario date/time
( 1,  7, 1, '2025-05-01 12:30:00', 'served',    0.00),   -- O1  Mehwish   AB R1
( 2,  8, 2, '2025-05-01 19:00:00', 'served',    0.00),   -- O2  Faisal    ED R2
( 3,  9, 1, '2025-05-02 13:00:00', 'served',    0.00),   -- O3  Sana      AB R3
( 4, 10, 2, '2025-05-02 20:00:00', 'served',    0.00),   -- O4  Kamran    ED R4
( 5, 11, 1, '2025-05-03 12:30:00', 'served',    0.00),   -- O5  Amna      AB R5
( 6, 12, 2, '2025-05-03 18:30:00', 'served',    0.00),   -- O6  Usman     ED R6
( 7, 13, 1, '2025-05-04 14:00:00', 'served',    0.00),   -- O7  Rabia     AB R7
( 8, 14, 2, '2025-05-04 20:30:00', 'served',    0.00),   -- O8  Hamza     ED R8
( 9, 15, 1, '2025-05-05 13:00:00', 'served',    0.00),   -- O9  Nida      AB R9
(10,  1, 2, '2025-05-05 19:00:00', 'served',    0.00),   -- O10 Sara      ED R10
(11,  2, 1, '2025-05-05 20:00:00', 'served',    0.00),   -- O11 Ali       AB R11
-- R12 Hina no-show: no order placed

-- Walk-in orders (no reservation) — explicit dates for historical accuracy
(NULL, 5, 2, '2025-05-04 15:30:00', 'served',    0.00),  -- O12 Zara walk-in ED (May 04)
(NULL, 4, 1, '2025-05-05 14:00:00', 'served',    0.00),  -- O13 Omar walk-in AB (May 05)

-- Today May 06 – morning (served before 14:00)
(13,  1, 1, '2025-05-06 12:00:00', 'served',    0.00),   -- O14 Sara      AB R13
(14,  4, 2, '2025-05-06 12:30:00', 'served',    0.00),   -- O15 Omar      ED R14
(15,  7, 1, '2025-05-06 13:00:00', 'served',    0.00),   -- O16 Mehwish   AB R15
(16,  8, 2, '2025-05-06 13:00:00', 'served',    0.00),   -- O17 Faisal    ED R16 (bar)
(17,  9, 1, '2025-05-06 13:30:00', 'served',    0.00),   -- O18 Sana      AB R17

-- Today May 06 – walk-in (being prepared 13:00 AB)
(NULL, 6, 1, '2025-05-06 13:00:00', 'preparing', 0.00),  -- O19 Bilal walk-in AB

-- Today May 06 – active / just seated (scenario snapshot: 14:00)
(18,  5, 2, '2025-05-06 14:00:00', 'placed',    0.00),   -- O20 Zara      ED R18 (T8 outdoor)
(19,  6, 1, '2025-05-06 14:00:00', 'placed',    0.00),   -- O21 Bilal     AB R19 (T7 outdoor)
(20, 10, 2, '2025-05-06 14:30:00', 'placed',    0.00),   -- O22 Kamran    ED R20 (T2)

-- Today May 06 – evening (pre-placed online)
(23,  2, 2, '2025-05-06 14:00:00', 'placed',    0.00),   -- O23 Ali       ED R23 (T6)
(24, 13, 1, '2025-05-06 14:00:00', 'placed',    0.00);   -- O24 Rabia     AB R24 (T8)

-- ORDER ITEMS
-- Trigger trg_update_order_total_insert recalculates totals automatically.
-- Items must belong to the restaurant of the corresponding order.

-- O1: Mehwish – AB (R1, table 3 = AB T3)
INSERT INTO Order_Items (order_id, item_id, quantity, unit_price) VALUES
(1,  1, 1,  850.00),   -- Crispy Chicken Bites     AB 
(1,  7, 1, 1650.00),   -- Creamy Alfredo Pasta     AB  
(1, 21, 1,  600.00);   -- Blue Lagoon Cooler       AB  

-- O2: Faisal – ED (R2, table 10 = ED T2)
INSERT INTO Order_Items (order_id, item_id, quantity, unit_price) VALUES
(2,  5, 1,  950.00),   -- Spicy Loaded Fries       ED  
(2, 12, 1, 2600.00),   -- Smoky BBQ Beef Ribs      ED  
(2, 17, 1,  900.00),   -- Dark Chocolate Brownie   ED  
(2, 22, 1,  650.00);   -- Caramel Cold Brew        ED  

-- O3: Sana – AB (R3, table 6 = AB T6)
INSERT INTO Order_Items (order_id, item_id, quantity, unit_price) VALUES
(3,  4, 1, 1100.00),   -- Lemon Herb Calamari      AB  
(3,  6, 1, 1850.00),   -- Grilled Chicken Steak    AB  
(3, 11, 1, 2400.00),   -- Seafood Risotto          AB  
(3, 16, 1,  950.00),   -- Tropical Fruit Tart      AB  
(3, 18, 2,  300.00);   -- Fresh Lemonade           AB  

-- O4: Kamran – ED (R4, table 11 = ED T3)  (anniversary)
INSERT INTO Order_Items (order_id, item_id, quantity, unit_price) VALUES
(4,  2, 1, 1250.00),   -- Garlic Butter Prawns     ED  
(4,  9, 2, 2100.00),   -- Pan Seared Fish          ED  
(4, 13, 2,  850.00),   -- Chocolate Lava Cake      ED  
(4, 19, 2,  550.00);   -- Iced Coffee              ED  

-- O5: Amna – AB (R5, table 1 = AB T1)
INSERT INTO Order_Items (order_id, item_id, quantity, unit_price) VALUES
(5,  3, 1,  900.00),   -- Stuffed Mushroom Caps    AB  
(5,  8, 1, 1750.00),   -- Beef Burger Deluxe       AB  
(5, 21, 1,  600.00);   -- Blue Lagoon Cooler       AB  

-- O6: Usman – ED (R6, table 16 = ED T8)  (birthday group x6)
INSERT INTO Order_Items (order_id, item_id, quantity, unit_price) VALUES
(6,  1, 2,  850.00),   -- Crispy Chicken Bites     ED  
(6,  5, 2,  950.00),   -- Spicy Loaded Fries       ED  
(6,  6, 2, 1850.00),   -- Grilled Chicken Steak    ED  
(6, 12, 2, 2600.00),   -- Smoky BBQ Beef Ribs      ED  
(6, 17, 3,  900.00),   -- Dark Chocolate Brownie   ED  
(6, 20, 3,  650.00),   -- Strawberry Milkshake     ED  
(6, 22, 3,  650.00);   -- Caramel Cold Brew        ED  

-- O7: Rabia – AB (R7, table 7 = AB T7)  (group of 4)
INSERT INTO Order_Items (order_id, item_id, quantity, unit_price) VALUES
(7,  4, 1, 1100.00),   -- Lemon Herb Calamari      AB  
(7,  1, 1,  850.00),   -- Crispy Chicken Bites     AB  
(7,  9, 2, 2100.00),   -- Pan Seared Fish          AB  
(7, 10, 2, 1600.00),   -- Chicken Stir Fry         AB  
(7, 15, 2,  750.00),   -- Vanilla Ice Cream Sundae AB  
(7, 18, 3,  300.00);   -- Fresh Lemonade           AB  

-- O8: Hamza – ED (R8, table 13 = ED T5)
INSERT INTO Order_Items (order_id, item_id, quantity, unit_price) VALUES
(8,  3, 1,  900.00),   -- Stuffed Mushroom Caps    ED  
(8,  8, 2, 1750.00),   -- Beef Burger Deluxe       ED  
(8, 14, 2,  900.00),   -- Classic Cheesecake       ED  
(8, 19, 2,  550.00);   -- Iced Coffee              ED  

-- O9: Nida – AB (R9, table 4 = AB T4)  (nut allergy)
INSERT INTO Order_Items (order_id, item_id, quantity, unit_price) VALUES
(9,  2, 1, 1250.00),   -- Garlic Butter Prawns     AB  
(9, 11, 1, 2400.00),   -- Seafood Risotto          AB  
(9, 13, 1,  850.00),   -- Chocolate Lava Cake      AB  
(9, 21, 1,  600.00);   -- Blue Lagoon Cooler       AB  

-- O10: Sara – ED (R10, table 12 = ED T4)
INSERT INTO Order_Items (order_id, item_id, quantity, unit_price) VALUES
(10,  5, 1,  950.00),  -- Spicy Loaded Fries       ED  
(10,  6, 2, 1850.00),  -- Grilled Chicken Steak    ED  
(10, 17, 2,  900.00),  -- Dark Chocolate Brownie   ED  
(10, 22, 2,  650.00);  -- Caramel Cold Brew        ED  

-- O11: Ali – AB (R11, table 5 = AB T5)
INSERT INTO Order_Items (order_id, item_id, quantity, unit_price) VALUES
(11,  4, 1, 1100.00),  -- Lemon Herb Calamari      AB  
(11,  7, 1, 1650.00),  -- Creamy Alfredo Pasta     AB  
(11,  8, 1, 1750.00),  -- Beef Burger Deluxe       AB  
(11, 16, 1,  950.00),  -- Tropical Fruit Tart      AB  
(11, 18, 2,  300.00);  -- Fresh Lemonade           AB  

-- O12: Zara walk-in – ED
INSERT INTO Order_Items (order_id, item_id, quantity, unit_price) VALUES
(12,  8, 1, 1750.00),  -- Beef Burger Deluxe       ED  
(12, 22, 1,  650.00);  -- Caramel Cold Brew        ED  

-- O13: Omar walk-in – AB
INSERT INTO Order_Items (order_id, item_id, quantity, unit_price) VALUES
(13,  3, 1,  900.00),  -- Stuffed Mushroom Caps    AB  
(13, 10, 1, 1600.00),  -- Chicken Stir Fry         AB  
(13, 14, 1,  900.00),  -- Classic Cheesecake       AB  
(13, 21, 1,  600.00);  -- Blue Lagoon Cooler       AB  

-- O14: Sara – AB R13 (table 2 = AB T2)
INSERT INTO Order_Items (order_id, item_id, quantity, unit_price) VALUES
(14,  6, 1, 1850.00),  -- Grilled Chicken Steak    AB  
(14, 13, 1,  850.00),  -- Chocolate Lava Cake      AB  
(14, 18, 1,  300.00);  -- Fresh Lemonade           AB  

-- O15: Omar – ED R14 (table 15 = ED T7)
INSERT INTO Order_Items (order_id, item_id, quantity, unit_price) VALUES
(15,  5, 1,  950.00),  -- Spicy Loaded Fries       ED  
(15, 12, 1, 2600.00),  -- Smoky BBQ Beef Ribs      ED  
(15, 19, 2,  550.00);  -- Iced Coffee              ED  

-- O16: Mehwish – AB R15 (table 3 = AB T3)
INSERT INTO Order_Items (order_id, item_id, quantity, unit_price) VALUES
(16,  1, 1,  850.00),  -- Crispy Chicken Bites     AB  
(16,  7, 1, 1650.00),  -- Creamy Alfredo Pasta     AB  
(16, 16, 1,  950.00),  -- Tropical Fruit Tart      AB  
(16, 18, 1,  300.00);  -- Fresh Lemonade           AB  

-- O17: Faisal – ED R16 (table 9 = ED T1 bar)
INSERT INTO Order_Items (order_id, item_id, quantity, unit_price) VALUES
(17,  8, 1, 1750.00),  -- Beef Burger Deluxe       ED  
(17, 22, 1,  650.00);  -- Caramel Cold Brew        ED  

-- O18: Sana – AB R17 (table 1 = AB T1)
INSERT INTO Order_Items (order_id, item_id, quantity, unit_price) VALUES
(18,  4, 1, 1100.00),  -- Lemon Herb Calamari      AB  
(18, 11, 1, 2400.00),  -- Seafood Risotto          AB  
(18, 21, 1,  600.00);  -- Blue Lagoon Cooler       AB  

-- O19: Bilal walk-in – AB (preparing)
INSERT INTO Order_Items (order_id, item_id, quantity, unit_price) VALUES
(19,  3, 1,  900.00),  -- Stuffed Mushroom Caps    AB  
(19,  9, 1, 2100.00),  -- Pan Seared Fish          AB  
(19, 15, 1,  750.00),  -- Vanilla Ice Cream Sundae AB  
(19, 18, 1,  300.00);  -- Fresh Lemonade           AB  

-- O20: Zara – ED R18 (table 16 = ED T8 outdoor)  (just placed)
INSERT INTO Order_Items (order_id, item_id, quantity, unit_price) VALUES
(20,  2, 2, 1250.00),  -- Garlic Butter Prawns     ED  
(20, 12, 2, 2600.00),  -- Smoky BBQ Beef Ribs      ED  
(20, 17, 2,  900.00),  -- Dark Chocolate Brownie   ED  
(20, 20, 3,  650.00);  -- Strawberry Milkshake     ED  

-- O21: Bilal – AB R19 (table 7 = AB T7 outdoor)  (just placed)
INSERT INTO Order_Items (order_id, item_id, quantity, unit_price) VALUES
(21,  4, 1, 1100.00),  -- Lemon Herb Calamari      AB  
(21,  1, 1,  850.00),  -- Crispy Chicken Bites     AB  
(21, 11, 2, 2400.00),  -- Seafood Risotto          AB  
(21, 21, 2,  600.00);  -- Blue Lagoon Cooler       AB  

-- O22: Kamran – ED R20 (table 10 = ED T2)  (just placed)
INSERT INTO Order_Items (order_id, item_id, quantity, unit_price) VALUES
(22,  3, 1,  900.00),  -- Stuffed Mushroom Caps    ED  
(22,  7, 1, 1650.00),  -- Creamy Alfredo Pasta     ED  
(22, 14, 1,  900.00),  -- Classic Cheesecake       ED  
(22, 19, 1,  550.00);  -- Iced Coffee              ED  

-- O23: Ali – ED R23 (table 14 = ED T6)  (evening pre-placed)
INSERT INTO Order_Items (order_id, item_id, quantity, unit_price) VALUES
(23,  5, 1,  950.00),  -- Spicy Loaded Fries       ED  
(23,  6, 2, 1850.00),  -- Grilled Chicken Steak    ED  
(23, 17, 2,  900.00),  -- Dark Chocolate Brownie   ED  
(23, 22, 2,  650.00);  -- Caramel Cold Brew        ED  

-- O24: Rabia – AB R24 (table 8 = AB T8 outdoor)  (group evening pre-placed)
INSERT INTO Order_Items (order_id, item_id, quantity, unit_price) VALUES
(24,  1, 2,  850.00),  -- Crispy Chicken Bites     AB  
(24,  4, 2, 1100.00),  -- Lemon Herb Calamari      AB  
(24,  9, 3, 2100.00),  -- Pan Seared Fish          AB  
(24, 10, 3, 1600.00),  -- Chicken Stir Fry         AB  
(24, 13, 3,  850.00),  -- Chocolate Lava Cake      AB  
(24, 18, 4,  300.00);  -- Fresh Lemonade           AB  

-- REVIEWS
INSERT INTO Reviews (customer_id, restaurant_id, rating, comment, review_date) VALUES
( 7, 1, 4, 'Lovely atmosphere and great pasta. Will be back.',                      '2025-05-01'),
( 8, 2, 5, 'The ribs were absolutely phenomenal. Best BBQ in town!',               '2025-05-01'),
( 9, 1, 5, 'Seafood Risotto is a must-try. Staff was very attentive.',             '2025-05-02'),
(10, 2, 5, 'Perfect anniversary dinner. Romantic setting, loved it.',              '2025-05-03'),
(11, 1, 3, 'Food was good but service was a bit slow today.',                      '2025-05-03'),
(12, 2, 5, 'Amazing birthday experience! Staff surprised us with decor.',          '2025-05-04'),
(13, 1, 4, 'Pan Seared Fish was perfectly cooked. Enjoyed the outdoor section.',   '2025-05-04'),
(14, 2, 4, 'Solid menu, portions are generous. Caramel Cold Brew is addictive.',   '2025-05-05'),
(15, 1, 5, 'Excellent food and very accommodating about my nut allergy.',          '2025-05-05'),
( 1, 2, 4, 'Great variety at Ember District. Spicy Loaded Fries are a hit.',      '2025-05-05'),
( 2, 1, 4, 'Beef Burger Deluxe and Lemonade, simple and satisfying.',             '2025-05-05'),
( 1, 1, 5, 'Great ambiance and excellent steak.',                                   '2025-05-06'),
( 7, 1, 5, 'Came back again, still fantastic. Tropical Fruit Tart is divine.',   '2025-05-06'),
( 8, 2, 4, 'Quick lunch at the bar. Efficient service, tasty burger.',             '2025-05-06');
