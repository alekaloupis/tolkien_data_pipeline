-- ==============================================================================
-- Modelo: mart_gender_char
-- Camada: Gold (Mart / Analítica)
-- Descrição: Tabela analítica que calcula a volumetria e a distribuição percentual 
--            de personagens agrupados por gênero (gender_char).
-- Granularidade: 1 linha por gênero(gender_char).
-- Fonte: dim_char
-- Materialização: table (persistido fisicamente para performance de consumo em BI).
-- 
-- Lógica de Negócio / Técnica:
--   - qtd_char: Contagem total de personagens por gênero.
--   - perc_char: Calcula a representatividade percentual de cada gênero sobre o total global de personagens.
-- ==============================================================================


{{config (materialized = 'table')}}

select
gender_char, 
count(character_key) as qtd_char,
round(100.0 * count(character_key) / sum(count(*)) over (),1) as perc_char
from {{ ref ('dim_char') }}
group by gender_char
