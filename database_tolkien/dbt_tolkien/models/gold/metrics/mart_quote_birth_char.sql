-- ==============================================================================
-- Modelo: mart_quote_birth_char
-- Camada: Gold (Mart / Analítica)
-- Descrição: Tabela analítica que calcula a volumetria de diálogos dos 
--            personagens agrupados por gênero (gender_char).
-- Granularidade: 1 linha por gênero (gender_char).
-- Fonte: dim_char
-- Materialização: table (persistido fisicamente para performance de consumo em BI).
-- 
-- Lógica de Negócio / Técnica:
--   - qtde_dialogos: Contagem total de diálogos por gênero.
-- ==============================================================================



{{config (materialized = 'table')}}

select 
birth_char, 
count(quote_key) as qtde_dialogos
from {{ ref ('fact_quote') }}
group by birth_char
