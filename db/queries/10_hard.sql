--Найти гостей, у которых есть хотя бы одно завершённое бронирование (status = 'completed'), и сравнить для каждого такого гостя его суммарные траты в ресторане с суммой минимальных депозитов всех забронированных им столиков (вывести разницу и статус выполнения депозита)
with completed_bookings as (
    select tb.guest_id,
           count(tb.booking_id) as bookings_count,
           sum(dt.min_deposit) as total_required_deposit
    from table_booking as tb
    join dining_table as dt using (table_id)
    where tb.status = 'completed'
    group by tb.guest_id
),
guest_spending as (
    select go.guest_id,
           coalesce(sum(oi.quantity * oi.unit_price), 0) as total_spent
    from guest_order as go
    join order_item as oi using (order_id)
    where go.status = 'paid'
      and go.guest_id is not null
    group by go.guest_id
)
select g.guest_id,
       g.last_name || ' ' || g.first_name as guest_name,
       cb.bookings_count,
       cb.total_required_deposit,
       coalesce(gs.total_spent, 0.00) as total_spent,
       coalesce(gs.total_spent, 0.00) - cb.total_required_deposit as balance_diff,
       case
           when coalesce(gs.total_spent, 0.00) >= cb.total_required_deposit then 'Covered'
           else 'Below deposit'
       end as deposit_status
from completed_bookings as cb
join guest as g using (guest_id)
left join guest_spending as gs using (guest_id)
order by total_spent desc, g.last_name asc;
