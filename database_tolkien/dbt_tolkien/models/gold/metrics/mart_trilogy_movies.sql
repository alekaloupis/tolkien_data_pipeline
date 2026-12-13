-- ==============================================================================
-- Modelo: mart_trilogy_movies
-- Camada: Gold (Mart / Analítica)
-- Descrição: Tabela analítica agregada no nível de Trilogia. Consolida métricas 
--            de todos os filmes de uma mesma franquia (tempo total, orçamento, 
--            bilheteria, prêmios e avaliação crítica).
-- Granularidade: 1 linha por Trilogia (trilogy_name).
-- Fonte: dim_movie
-- Materialização: table (persistido fisicamente para performance de consumo em BI).
-- 
-- Lógica de Negócio / Técnica:
--   - Utiliza CTE (tabela1) para separar a etapa de agregação (SUM, AVG, COUNT) 
--     da etapa de formatação e cálculo de KPIs, garantindo legibilidade e manutenção.
--   - runtime_agg: Converte o tempo total de minutos para o formato "XhYmin".
--   - noms_wins_perc: Calcula a taxa de conversão de indicações em vitórias no Oscar.
-- ==============================================================================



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
