{{config (materialized = 'table')}}


select 
gender_char, 
count(quote_key) as qtde_dialogos,
round(100 * count(quote_key) / sum (count(quote_key)) over(),1) as prop_dialogos
from  {{ ref ('fact_quote') }}
group by gender_char
