{{ config(materialized='table') }}

select 
UPPER(_id) as id_movie,
UPPER(name) as name_movie,
"runtimeInMinutes" as runtime, 
"budgetInMillions"  as budget_millions,
ROUND("boxOfficeRevenueInMillions" ) as boxoffice_millions,
"academyAwardNominations"  as academy_award_noms, 
"academyAwardWins"  as academy_award_wins,
ROUND("rottenTomatoesScore") as rotten_tomatoes_score
from  {{ ref('bronze_movie') }}