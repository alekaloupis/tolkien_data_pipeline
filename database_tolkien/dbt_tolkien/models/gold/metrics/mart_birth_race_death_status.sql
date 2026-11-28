{{config (materialized = 'table')}}

select
birth_char, 
race_char, 
death_status,
count(character_key) as qtde_char
from {{ ref ('dim_char') }}
group by birth_char,race_char, death_status