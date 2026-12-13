-- ==============================================================================
-- Modelo: mart_birth_death_status_char
-- Camada: Gold (Mart / Analítica)
-- Descrição: Tabela analítica que calcula a volumetria 
--            de personagens agrupados por sua era de nascimento (birth_char) + status de mortalidade (death_status)
-- Granularidade: 1 linha por era de nascimento (birth_char).
-- Fonte: dim_char
-- Materialização: table (persistido fisicamente para performance de consumo em BI).
-- 
-- Lógica de Negócio / Técnica:
--   - qtd_char: Contagem total de personagens cruzando as variaveis era de nascimento (birth_char) + status de mortalidade (death_status)
-- ==============================================================================




{{config (materialized = 'table')}}


select
birth_char, 
death_status,
count(character_key) as qtde_char
from {{ ref ('dim_char') }}
group by birth_char,death_status
