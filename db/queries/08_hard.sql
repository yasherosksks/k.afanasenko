--Составить рейтинг зон зала по суммарной выручке от оплаченных заказов с учётом персональной скидки гостя, присвоив ранг каждой зоне (при равной выручке места совпадают), а также рассчитать долю каждой зоны в общей выручке ресторана в процентах
with order_totals as (
    select go.order_id,
           dt.zone_id,
           sum(oi.quantity * oi.unit_price)
               * (100 - coalesce(g.discount_pct, 0)) / 100.0 as net_amount
    from guest_order as go
    join dining_table as dt using (table_id)
    join order_item as oi using (order_id)
    left join guest as g using (guest_id)
    where go.status = 'paid'
    group by go.order_id, dt.zone_id, g.discount_pct
),
zone_revenue as (
    select hz.zone_id,
           hz.name as zone_name,
           count(ot.order_id) as paid_orders_count,
           round(coalesce(sum(ot.net_amount), 0), 2) as revenue
    from hall_zone as hz
    left join order_totals as ot using (zone_id)
    group by hz.zone_id, hz.name
)
select rank() over (order by revenue desc) as place,
       zone_name,
       paid_orders_count,
       revenue,
       round(revenue * 100.0 / nullif(sum(revenue) over (), 0), 2) as revenue_share_pct
from zone_revenue
order by place asc, zone_name asc;
