--- ==============================================================================
-- Modelo: mart_realm_char
-- Camada: Gold (Mart / Analítica)
-- Descrição: Tabela analítica que calcula a volumetria de personagens por reino a qual pertencem
-- Granularidade: 1 linha por reino (realm_char).
-- Fonte: dim_char
-- Materialização: table (persistido fisicamente para performance de consumo em BI).
-- 
-- Lógica de Negócio / Técnica:
--   - qtd_char: Contagem total de personagens por reino 
-- ==============================================================================

{{config (materialized = 'table')}}

select 
realm_char, 
count(character_key) as qtd_char
from {{ ref ('dim_char') }}
group by realm_char 
