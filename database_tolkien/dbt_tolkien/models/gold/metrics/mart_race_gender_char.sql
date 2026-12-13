--- ==============================================================================
-- Modelo: mart_race_gender_char
-- Camada: Gold (Mart / Analítica)
-- Descrição: Tabela analítica que calcula a volumetria de personagens cruzando as variáveis de gênero e raça 
-- seguida do cálculo da distribuição percentual de gênero dentro de cada raça existente.  
-- Granularidade: 1 linha por (race_char + gender_char)
-- Fonte: dim_char
-- Materialização: table (persistido fisicamente para performance de consumo em BI).
-- 
-- Lógica de Negócio / Técnica:
--   - qtd_char: Contagem total de personagem cruzando as variáveis de raça e gênero
--   - prop_gender: Distribuição de gênero dentro de cada raça de personagens
-- ==============================================================================



{{config (materialized = 'table')}}

select
race_char, 
gender_char, 
count(character_key) as qtd_char,
round(100.0 * count(character_key) / sum (count(character_key))over (
      partition by race_char),2) as prop_gender
from {{ ref ('dim_char') }}
group by race_char, gender_char
