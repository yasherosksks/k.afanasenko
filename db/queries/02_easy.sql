--Найти топ-5 постоянных гостей с самой высокой персональной скидкой, которые зарегистрировались в системе начиная с февраля 2025 года
select guest_id,
       first_name,
       last_name,
       discount_pct,
       registered_at
from guest
where registered_at >= timestamptz '2025-02-01 00:00:00+03'
  and discount_pct > 0
order by discount_pct desc, registered_at asc, guest_id asc
limit 5;
