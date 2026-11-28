{{config (materialized = 'table')}}

select 
birth_char, 
count(quote_key) as qtde_dialogos
from {{ ref ('fact_quote') }}
group by birth_char
