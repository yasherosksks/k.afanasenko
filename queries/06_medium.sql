-- Вывести список всех оплаченных заказов (status = 'paid') с указанием номера столика, фамилии и имени гостя (или отметки 'Walk-in guest', если заказ оформлен без регистрации), а также итоговой суммы чека
select go.order_id,
       dt.table_number,
       coalesce(g.last_name || ' ' || g.first_name, 'Walk-in guest') as guest_name,
       go.opened_at,
       sum(oi.quantity * oi.unit_price) as total_amount
from guest_order as go
join dining_table as dt using (table_id)
join order_item as oi using (order_id)
left join guest as g using (guest_id)
where go.status = 'paid'
group by go.order_id, dt.table_number, g.last_name, g.first_name, go.opened_at
order by total_amount desc, go.order_id asc;
