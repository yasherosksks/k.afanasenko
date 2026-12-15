--Вывести количество столиков и суммарную вместимость посадочных мест для каждой зоны зала, включая зоны, в которых пока не расставлены столики
select hz.zone_id,
       hz.name as zone_name,
       hz.floor_number,
       count(dt.table_id) as tables_count,
       coalesce(sum(dt.seats_count), 0) as total_seats
from hall_zone as hz
left join dining_table as dt using (zone_id)
group by hz.zone_id, hz.name, hz.floor_number
order by total_seats desc, hz.name asc;
