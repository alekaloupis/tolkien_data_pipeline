-- ==============================================================================
-- Modelo: mart_birth_char 
-- Camada: Gold (Mart / Analítica)
-- Descrição: Tabela analítica que calcula a volumetria e a distribuição percentual 
--            de personagens agrupados por sua era de nascimento (birth_char).
-- Granularidade: 1 linha por era de nascimento (birth_char).
-- Fonte: dim_char
-- Materialização: table (persistido fisicamente para performance de consumo em BI).
-- 
-- Lógica de Negócio / Técnica:
--   - qtd_char: Contagem total de personagens por era.
--   - perc_char: Calcula a representatividade percentual de cada era sobre o total global de personagens.
-- ==============================================================================



{{config (materialized = 'table')}}

select
birth_char, 
count(character_key) as qtd_char,
round(100.0 * count(character_key) / sum(count(*)) over (),1) as perc_char
from {{ ref ('dim_char') }}
group by birth_char
