--вывести список всех доступных к заказу основных блюд (main) стоимостью от 1000 до 2500 рублей, отсортированный по возрастанию цены и названию блюда
select dish_id,
       title,
       price,
       weight_grams,
       prep_minutes
from dish
where category = 'main'
  and is_available = true
  and price between 1000.00 and 2500.00
order by price asc, title asc;
