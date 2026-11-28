{{config (materialized = 'table')}}


with tabela1 as (
select
    trilogy_name,
    count(*) as qtd_filmes,
    sum(runtime) as runtime_total,
    sum(budget_millions) as budget_total,
    sum(boxoffice_millions) as boxoffice_total,
    sum(academy_award_noms) as total_noms,
    sum(academy_award_wins) as total_wins,
    avg(rotten_tomatoes_score) as media_rotten_tomatoes
from {{ ref ('dim_movie') }}
group by trilogy_name
)
select
trilogy_name, 
qtd_filmes, 
runtime_total,
floor(runtime_total / 60) || 'h' || (runtime_total % 60) || 'min' as runtime_agg,
budget_total,
boxoffice_total,
total_noms, 
total_wins, 
ROUND (100 * total_wins / total_noms) as noms_wins_perc,
media_rotten_tomatoes 
from tabela1
