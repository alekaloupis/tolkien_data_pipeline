--- ==============================================================================
-- Modelo: mart_quote_movie
-- Camada: Gold (Mart / Analítica)
-- Descrição: Tabela analítica que calcula a volumetria e a distribuição percentual de diálogos por filme
-- Granularidade: 1 linha por filme (name_movie).
-- Fonte: fact_quote
-- Materialização: table (persistido fisicamente para performance de consumo em BI).
-- 
-- Lógica de Negócio / Técnica:
--   - qtde_dialogos: Contagem total de diálogos por filme
--   - prop_dialogos: Distribuição percentual de diálogos por filme
-- ==============================================================================


{{config (materialized = 'table')}}

select 
name_movie, 
count(quote_key) as qtde_dialogos,
round(100 * count(quote_key) / sum (count(quote_key)) over(),1) as prop_dialogos
from  {{ ref ('fact_quote') }}
group by name_movie
