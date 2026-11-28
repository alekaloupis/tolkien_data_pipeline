{{config (materialized = 'table')}}

SELECT
     {{dbt_utils.generate_surrogate_key(['id_char'])}} as character_key,
     id_char,
     name_char,
     race_char,
     birth_char,
     gender_char,
     death_char,
     case when death_char = 'UNKNOWN' then  'UNKNOWN'
	 when death_char = 'STILL ALIVE' then  'STILL ALIVE'
	 else 'DEAD' end as death_status,
     hair_char,
     realm_char,
     spouse_char
FROM {{ref ('silver_char')}}