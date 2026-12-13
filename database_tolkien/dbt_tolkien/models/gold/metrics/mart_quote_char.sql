-- ==============================================================================
-- Modelo: mart_quote_char
-- Camada: Gold (Mart / Analítica)
-- Descrição: Tabela analítica que calcula a volumetria de diálogos por personagem (name_char).
-- Granularidade: 1 linha por personagem (name_char).
-- Fonte: fact_quote
-- Materialização: table (persistido fisicamente para performance de consumo em BI).
-- 
-- Lógica de Negócio / Técnica:
--   - qtde_dialogos: Contagem total de diálogos por personagem.
-- ==============================================================================



{{config (materialized = 'table')}}

select 
name_char, 
count(quote_key) as qtde_dialogos
from  {{ ref ('fact_quote') }}
group by name_char
