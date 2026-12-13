-- ==============================================================================
-- Modelo: silver_movie
-- Camada: Silver (Cleansed / Intermediate)
-- Descrição: Tabela de filmes limpa, padronizada e enriquecida. 
-- Aplicação de funções para transformar os nomes das colunas, colunas renomeadas, arredondar valores para facilitar as analises futuras
-- Granularidade: 1 linha por filme (id_movie).
-- Fonte: bronze_movie
-- Materialização: table (persistido para garantir performance na camada Gold).
-- ==============================================================================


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
