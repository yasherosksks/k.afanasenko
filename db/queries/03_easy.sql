--Получить перечень всех уникальных вариантов вместимости столиков в ресторане, у которых не требуется минимальный депозит, по возрастанию количества мест
select distinct seats_count
from dining_table
where min_deposit = 0.00
order by seats_count asc;
