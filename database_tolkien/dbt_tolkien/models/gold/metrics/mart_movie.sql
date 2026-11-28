{{config (materialized = 'table')}}

select
movie_key, 
id_movie,
trilogy_name,
name_movie,
runtime,
floor(runtime / 60) || 'h' || (runtime % 60) || 'min' as runtime_agg,
DENSE_RANK() OVER (partition by trilogy_name ORDER BY runtime DESC) as ranking_time,
budget_millions,
DENSE_RANK() OVER (partition by trilogy_name ORDER BY budget_millions DESC) as ranking_budget,
ROUND(100.0 * budget_millions / 
SUM(budget_millions) OVER (partition by trilogy_name),1) AS perc_budget, 
boxoffice_millions,
DENSE_RANK() OVER (partition by trilogy_name ORDER BY boxoffice_millions DESC) as ranking_boxoffice,
ROUND(cast(boxoffice_millions * 100 / 
SUM(boxoffice_millions) OVER (partition by trilogy_name) as numeric),1) AS perc_boxoffice,
rotten_tomatoes_score,
academy_award_noms,
academy_award_wins,
ROUND(100.0 * academy_award_wins / nullif(academy_award_noms, 0), 1) as perc_noms_wins
from {{ ref ('dim_movie') }}