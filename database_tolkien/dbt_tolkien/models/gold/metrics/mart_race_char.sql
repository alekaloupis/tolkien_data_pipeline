{{config (materialized = 'table')}}

select
race_char,
count(character_key) as qtde_char,
round(100.0 * count(id_char) / sum (count(id_char)) over (),1) as prop_race_char,
count(case when death_status = 'STILL ALIVE' then 1 END) as total_alive,
count(case when death_status = 'DEAD' then 1 END) as total_dead,
count(case when death_status = 'UNKNOWN' then 1 END) as dead_alive_unknown,
round (100.0 * count(case when death_status = 'STILL ALIVE' then 1 END) / count(character_key),1) as porc_alive
from {{ ref ('dim_char') }} 
group by race_char
