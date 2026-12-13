-- ==============================================================================
-- Modelo: dim_char
-- Camada: Gold (Dimensional)
-- Descrição: Dimensão de personagens do universo Tolkien. Enriquecida com 
--            Surrogate Key (via dbt_utils) e classificação de status de morte.
-- Granularidade: 1 linha por personagem (character_key).
-- Fonte: silver_char
-- Materialização: table (persistido para garantir performance em JOINs na camada de consumo).
-- ==============================================================================

{{config (materialized = 'table')}}

SELECT
	 -- Gera uma Surrogate Key (hash) para garantir unicidade e performance em JOINs.
     -- A chave é baseada no id_char (chave natural da fonte).
     {{dbt_utils.generate_surrogate_key(['id_char'])}} as character_key,
     id_char,
     name_char,
     race_char,
     birth_char,
     gender_char,
     death_char,
     -- Regra de Negócio: Categoriza o status de morte em 3 grupos (UNKNOWN, STILL ALIVE, DEAD).
     case when death_char = 'UNKNOWN' then  'UNKNOWN'
	 when death_char = 'STILL ALIVE' then  'STILL ALIVE'
	 else 'DEAD' end as death_status,
     hair_char,
     realm_char,
     spouse_char
FROM {{ref ('silver_char')}}
