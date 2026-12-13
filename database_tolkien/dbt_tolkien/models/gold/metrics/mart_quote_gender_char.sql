--- ==============================================================================
-- Modelo: mart_quote_gender_char
-- Camada: Gold (Mart / Analítica)
-- Descrição: Tabela analítica que calcula a volumetria e a distribuição percentual de diálogos dos filmes
-- por gênero do personagem
-- Granularidade: 1 linha por gênero do personagem (gender_char).
-- Fonte: fact_quote
-- Materialização: table (persistido fisicamente para performance de consumo em BI).
-- 
-- Lógica de Negócio / Técnica:
--   - qtde_dialogos: Contagem total de diálogos dos filmes por gênero
--   - prop_dialogos: Distribuição percentual de diálogos dos filmes por gênero 
-- ==============================================================================


{{config (materialized = 'table')}}


select 
gender_char, 
count(quote_key) as qtde_dialogos,
round(100 * count(quote_key) / sum (count(quote_key)) over(),1) as prop_dialogos
from  {{ ref ('fact_quote') }}
group by gender_char
