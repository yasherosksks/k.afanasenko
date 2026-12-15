--Для каждой категории меню (starter, main, dessert, drink) определить самое прибыльное блюдо (или несколько блюд при равенстве выручки) по оплаченным заказам и показать его отрыв от среднего значения выручки по этой же категории
with dish_sales as (
    select d.dish_id,
           d.title,
           d.category,
           coalesce(sum(oi.quantity * oi.unit_price) filter (where go.status = 'paid'), 0) as revenue
    from dish as d
    left join order_item as oi using (dish_id)
    left join guest_order as go using (order_id)
    group by d.dish_id, d.title, d.category
),
ranked_dishes as (
    select dish_id,
           title,
           category,
           revenue,
           round(avg(revenue) over (partition by category), 2) as category_avg_revenue,
           rank() over (partition by category order by revenue desc) as rnk
    from dish_sales
)
select category,
       title as top_dish,
       revenue as dish_revenue,
       category_avg_revenue,
       round(revenue - category_avg_revenue, 2) as diff_from_avg
from ranked_dishes
where rnk = 1
  and revenue > 0
order by dish_revenue desc, category asc, title asc;
