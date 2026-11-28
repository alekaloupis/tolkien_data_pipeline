{{config (materialized = 'table')}}

select 
name_char, 
name_movie,
count(quote_key) as qtde_dialogos
from  {{ ref ('fact_quote') }}
group by name_char, name_movie
