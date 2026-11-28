{{config (materialized = 'table')}}

select 
race_char, 
count(quote_key) as qtde_dialogos
from  {{ ref ('fact_quote') }} 
group by race_char