{{config (materialized = 'table')}}

select
race_char, 
gender_char, 
count(character_key) as qtd_char,
round(100.0 * count(character_key) / sum (count(character_key))over (
      partition by race_char),2) as prop_gender
from {{ ref ('dim_char') }}
group by race_char, gender_char
