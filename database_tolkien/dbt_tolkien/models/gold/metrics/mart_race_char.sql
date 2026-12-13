-- ==============================================================================
-- Modelo: mart_race_char
-- Camada: Gold (Mart / Analítica)
-- Descrição: Tabela analítica de personagens agrupados por Raça (race_char). 
--            Contém volumetria, representatividade percentual e o detalhamento 
--            do status de mortalidade (vivos, mortos e desconhecidos).
-- Granularidade: 1 linha por Raça (race_char).
-- Fonte: dim_char
-- Materialização: table (persistido fisicamente para performance de consumo em BI).
-- 
-- Lógica de Negócio / Técnica:
--   - qtde_char: Contagem total de personagens por raça.
--   - prop_race_char: Percentual que cada raça representa no total global de 
--     personagens. 
--   - total_alive / total_dead / dead_alive_unknown: Contagem da quantidade de personagens por raça 
--     e status da mortalidade   
--   - porc_alive: Taxa de sobrevivência interna de cada raça (vivos / total da raça).
-- ==============================================================================


{{config (materialized = 'table')}}

select
race_char,
count(character_key) as qtde_char,
round(100.0 * count(id_char) / sum (count(id_char)) over (),1) as prop_race_char,
count(case when death_status = 'STILL ALIVE' then 1 END) as total_alive,
count(case when death_status = 'DEAD' then 1 END) as total_dead,
count(case when death_status = 'UNKNOWN' then 1 END) as dead_alive_unknown,
round (100.0 * count(case when death_status = 'STILL ALIVE' then 1 END) / count(character_key),1) as porc_alive
from {{ ref ('dim_char') }} 
group by race_char
