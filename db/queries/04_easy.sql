--Посчитать общее количество гостей без указанного адреса электронной почты (email) и средний размер их персональной скидки
select count(guest_id) as guests_without_email,
       round(avg(discount_pct), 2) as avg_discount_pct
from guest
where email is null;
