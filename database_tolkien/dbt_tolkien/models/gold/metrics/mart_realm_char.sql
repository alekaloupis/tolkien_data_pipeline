{{config (materialized = 'table')}}

select 
realm_char, 
count(character_key) as qtd_char
from {{ ref ('dim_char') }}
group by realm_char 
