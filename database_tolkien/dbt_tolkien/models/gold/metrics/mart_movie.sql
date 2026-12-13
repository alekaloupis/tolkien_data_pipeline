-- ==============================================================================
-- Modelo: mart_movie
-- Camada: Gold (Mart / Analítica)
-- Descrição: Tabela analítica de filmes contendo dados brutos, formatação de tempo, 
--            rankings comparativos dentro de cada trilogia e métricas percentuais 
--            (orçamento, bilheteria e prêmios).
-- Granularidade: 1 linha por filme (movie_key).
-- Fonte: dim_movie
-- Materialização: table (persistido fisicamente para performance de consumo em BI).
-- 
-- Lógica de Negócio / Técnica:
--   - runtime_agg: Formata a duração em minutos para o padrão "XhYmin".
--   - ranking_time, ranking_budget, ranking_boxoffice: colunas para ranquear os filmes apenas dentro de sua 
--     própria trilogia de acordo com o tempo de duração do filme (ranking_time), 
--     orçamento (ranking_budget), bilheteria (ranking_boxoffice)    
--   - perc_budget e perc_boxoffice: Cálculo da representatividade percentual de cada filme no total da trilogia 
--     no quesito orçamento (perc_budget) e bilheteria (box_office)
--   - perc_noms_wins: Calcula a taxa de conversão de indicações em vitórias no Oscar
-- ==============================================================================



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
