{{config (materialized = 'table')}}

select
gender_char, 
count(character_key) as qtd_char,
round(100.0 * count(character_key) / sum(count(*)) over (),1) as perc_char
from {{ ref ('dim_char') }}
group by gender_char