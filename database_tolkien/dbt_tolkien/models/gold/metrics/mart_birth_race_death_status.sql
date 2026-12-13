-- ==============================================================================
-- Modelo: mart_birth_race_death_status
-- Camada: Gold (Mart / Analítica)
-- Descrição: Tabela analítica que calcula a volumetria de personagens agrupados por sua era de nascimento (birth_char) 
--           + raça do personagem (race_char) + status de mortalidade (death_status) 
-- Granularidade: 1 linha por (birth_char + race_char + death_status).
-- Fonte: dim_char
-- Materialização: table (persistido fisicamente para performance de consumo em BI).
-- 
-- Lógica de Negócio / Técnica:
--   - qtde_char: Contagem total de personagens cruzando as variaveis: era de nascimento (birth_char) + raça (race_char) +
--    + status de mortalidade (death_status)
-- ==============================================================================



{{config (materialized = 'table')}}

select
birth_char, 
race_char, 
death_status,
count(character_key) as qtde_char
from {{ ref ('dim_char') }}
group by birth_char,race_char, death_status
