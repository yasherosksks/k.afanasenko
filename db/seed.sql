truncate table
    order_item,
    guest_order,
    table_booking,
    dish,
    guest,
    dining_table,
    hall_zone
restart identity cascade;

insert into hall_zone (name, floor_number, is_smoking_allowed) values
('Main Hall', 1, false),
('Summer Veranda', 1, true),
('Panoramic Terrace', 2, true),
('VIP Lounge', 2, false),
('Fireplace Room', 1, false),
('Bar Counter Area', 1, false),
('Winter Garden', 2, false),
('Banquet Hall', 2, false),
('Basement Cellar', -1, false);

insert into dining_table (zone_id, table_number, seats_count, min_deposit) values
(1, 101, 2, 0.00),
(1, 102, 4, 0.00),
(1, 103, 4, 2000.00),
(2, 201, 2, 0.00),
(2, 202, 6, 3000.00),
(3, 301, 4, 5000.00),
(4, 401, 10, 15000.00),
(5, 501, 4, 4000.00),
(6, 601, 1, 0.00),
(8, 801, 12, 20000.00);

insert into guest (first_name, last_name, phone, email, discount_pct, registered_at) values
('Anna', 'Smirnova', '+79111000001', 'anna.smirnova@example.com', 10, '2025-01-10 12:15:00+03'),
('Dmitry', 'Volkov', '+79111000002', 'd.volkov@example.com', 5, '2025-01-14 18:40:00+03'),
('Elena', 'Kuznetsova', '+79111000003', null, 0, '2025-02-02 14:20:00+03'),
('Maxim', 'Popov', '+79111000004', 'max.popov@example.com', 15, '2025-02-11 20:05:00+03'),
('Olga', 'Sokolova', '+79111000005', 'olga.s@example.com', 0, '2025-02-19 13:10:00+03'),
('Ivan', 'Lebedev', '+79111000006', null, 5, '2025-03-01 19:30:00+03'),
('Maria', 'Kozlova', '+79111000007', 'maria.kozlova@example.com', 20, '2025-03-08 17:00:00+03'),
('Sergey', 'Novikov', '+79111000008', 's.novikov@example.com', 0, '2025-03-15 21:10:00+03'),
('Natalia', 'Morozova', '+79111000009', 'n.morozova@example.com', 10, '2025-03-22 15:45:00+03'),
('Alexey', 'Petrov', '+79111000010', null, 0, '2025-04-03 12:50:00+03'),
('Tatiana', 'Vasilieva', '+79111000011', 't.vasilieva@example.com', 30, '2025-04-10 19:00:00+03'),
('Pavel', 'Zaytsev', '+79111000012', 'pavel.z@example.com', 5, '2025-04-18 16:30:00+03'),
('Irina', 'Solovieva', '+79111000013', 'irina.sol@example.com', 10, '2025-05-01 14:00:00+03'),
('Andrey', 'Borisov', '+79111000014', null, 0, '2025-05-09 20:20:00+03'),
('Ksenia', 'Yakovleva', '+79111000015', 'ksenia.ya@example.com', 15, '2025-05-14 18:10:00+03'),
('Roman', 'Grigoriev', '+79111000016', 'roman.g@example.com', 0, '2025-05-20 11:30:00+03');

insert into dish (title, category, price, weight_grams, prep_minutes, is_available) values
('Beef Carpaccio', 'starter', 890.00, 140, 10, true),
('Caesar Salad with Shrimp', 'starter', 760.00, 230, 12, true),
('Bruschetta with Salmon', 'starter', 640.00, 160, 8, true),
('Burrata with Tomatoes', 'starter', 950.00, 250, 7, false),
('Ribeye Steak', 'main', 3200.00, 350, 25, true),
('Grilled Sea Bass', 'main', 1850.00, 280, 20, true),
('Duck Confit', 'main', 1690.00, 320, 22, true),
('Truffle Risotto', 'main', 1290.00, 300, 18, true),
('Carbonara Pasta', 'main', 820.00, 310, 15, true),
('Tiramisu Classic', 'dessert', 540.00, 150, 5, true),
('Chocolate Fondant', 'dessert', 620.00, 170, 15, true),
('Cheesecake New York', 'dessert', 510.00, 160, 5, true),
('Espresso', 'drink', 220.00, 40, 2, true),
('Cappuccino', 'drink', 310.00, 180, 3, true),
('Fresh Orange Juice', 'drink', 450.00, 250, 4, true),
('Still Mineral Water', 'drink', 290.00, 500, 0, true);

insert into table_booking (guest_id, table_id, period, guests_count, status, comment) values
(1, 1, '[2025-06-01 18:00:00+03, 2025-06-01 20:00:00+03)', 2, 'completed', 'Window seat please'),
(2, 2, '[2025-06-01 19:00:00+03, 2025-06-01 21:30:00+03)', 4, 'completed', null),
(3, 6, '[2025-06-02 20:00:00+03, 2025-06-02 23:00:00+03)', 3, 'completed', 'Birthday dinner'),
(4, 7, '[2025-06-03 19:00:00+03, 2025-06-03 23:00:00+03)', 8, 'completed', 'Business meeting'),
(5, 4, '[2025-06-04 14:00:00+03, 2025-06-04 16:00:00+03)', 2, 'cancelled', 'Plans changed'),
(1, 1, '[2025-06-05 18:00:00+03, 2025-06-05 20:00:00+03)', 2, 'completed', null),
(7, 7, '[2025-06-06 19:00:00+03, 2025-06-06 22:30:00+03)', 9, 'completed', 'Anniversary'),
(8, 3, '[2025-06-07 18:30:00+03, 2025-06-07 20:30:00+03)', 4, 'confirmed', null),
(11, 10, '[2025-06-08 17:00:00+03, 2025-06-08 22:00:00+03)', 12, 'confirmed', 'Corporate banquet'),
(15, 8, '[2025-06-09 20:00:00+03, 2025-06-09 22:00:00+03)', 4, 'confirmed', 'Quiet corner');

insert into guest_order (table_id, guest_id, opened_at, closed_at, status) values
(1, 1, '2025-06-01 18:10:00+03', '2025-06-01 19:50:00+03', 'paid'),
(2, 2, '2025-06-01 19:15:00+03', '2025-06-01 21:20:00+03', 'paid'),
(6, 3, '2025-06-02 20:10:00+03', '2025-06-02 22:45:00+03', 'paid'),
(7, 4, '2025-06-03 19:10:00+03', '2025-06-03 22:50:00+03', 'paid'),
(1, 1, '2025-06-05 18:05:00+03', '2025-06-05 19:55:00+03', 'paid'),
(7, 7, '2025-06-06 19:15:00+03', '2025-06-06 22:15:00+03', 'paid'),
(9, null, '2025-06-07 13:10:00+03', '2025-06-07 13:45:00+03', 'paid'),
(4, 6, '2025-06-07 15:00:00+03', '2025-06-07 16:10:00+03', 'cancelled'),
(3, 8, '2025-06-07 18:40:00+03', null, 'open'),
(8, 15, '2025-06-09 20:05:00+03', null, 'open');

insert into order_item (order_id, dish_id, quantity, unit_price) values
(1, 1, 1, 890.00),
(1, 6, 1, 1850.00),
(1, 14, 2, 310.00),
(2, 2, 2, 760.00),
(2, 9, 2, 820.00),
(2, 10, 2, 540.00),
(3, 3, 2, 640.00),
(3, 5, 2, 3200.00),
(3, 11, 2, 620.00),
(3, 16, 2, 290.00),
(4, 1, 4, 890.00),
(4, 5, 4, 3200.00),
(4, 7, 2, 1690.00),
(4, 13, 6, 220.00),
(5, 8, 1, 1290.00),
(5, 15, 2, 450.00),
(6, 2, 3, 760.00),
(6, 6, 4, 1850.00),
(6, 12, 4, 510.00),
(6, 16, 3, 290.00),
(7, 13, 1, 220.00),
(7, 10, 1, 540.00),
(8, 9, 1, 820.00),
(9, 1, 2, 890.00),
(9, 7, 2, 1690.00),
(10, 3, 1, 640.00),
(10, 8, 2, 1290.00);
