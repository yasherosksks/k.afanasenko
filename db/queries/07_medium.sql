--Определить блюда, которые были заказаны в оплаченных заказах суммарно не менее 3 порций, и вывести выручку по каждому такому блюду
select d.dish_id,
       d.title,
       d.category,
       sum(oi.quantity) as total_portions,
       sum(oi.quantity * oi.unit_price) as total_revenue
from dish as d
join order_item as oi using (dish_id)
join guest_order as go using (order_id)
where go.status = 'paid'
group by d.dish_id, d.title, d.category
having sum(oi.quantity) >= 3
order by total_revenue desc, total_portions desc, d.title asc;
