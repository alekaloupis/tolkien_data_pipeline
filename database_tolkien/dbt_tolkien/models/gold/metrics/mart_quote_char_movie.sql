--- ==============================================================================
-- Modelo: mart_quote_char_movie
-- Camada: Gold (Mart / Analítica)
-- Descrição: Tabela analítica que calcula a volumetria de diálogos cruzando as variáveis:
--            nome do personagem (name_char) + nome do filme (name_movie)
-- Granularidade: 1 linha por (name_char + name_movie).
-- Fonte: fact_quote
-- Materialização: table (persistido fisicamente para performance de consumo em BI).
-- 
-- Lógica de Negócio / Técnica:
--   - qtde_dialogos: Contagem total de diálogos cruzando as variáveis:
--     nome do personagem (name_char) + nome do filme (name_movie)
-- ==============================================================================


{{config (materialized = 'table')}}

select 
name_char, 
name_movie,
count(quote_key) as qtde_dialogos
from  {{ ref ('fact_quote') }}
group by name_char, name_movie
