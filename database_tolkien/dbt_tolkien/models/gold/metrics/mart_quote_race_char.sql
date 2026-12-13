--- ==============================================================================
-- Modelo: mart_quote_race_char
-- Camada: Gold (Mart / Analítica)
-- Descrição: Tabela analítica que calcula a volumetria de diálogos distribuída por raça do personagem
-- Granularidade: 1 linha por raça (race_char).
-- Fonte: fact_quote
-- Materialização: table (persistido fisicamente para performance de consumo em BI).
-- 
-- Lógica de Negócio / Técnica:
--   - qtde_dialogos: Contagem total de diálogos do filme por raça do personagem
-- ==============================================================================


{{config (materialized = 'table')}}

select 
race_char, 
count(quote_key) as qtde_dialogos
from  {{ ref ('fact_quote') }} 
group by race_char
