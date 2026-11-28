{{config (materialized = 'table')}}

with quotes  AS (
     SELECT * 
     FROM {{ref ('silver_quote')}}

),
characters AS (
    SELECT *
    FROM {{ref('dim_char')}}
),

movies AS (
    SELECT *
    FROM {{ref('dim_movie')}} 

)

SELECT 
     {{dbt_utils.generate_surrogate_key(['t.id_quote'])}} as quote_key,
     m.movie_key as movie_key,  
     m.name_movie as name_movie,
     c.character_key as character_key,
     c.name_char as name_char,
     c.race_char as race_char,
     c.birth_char as birth_char,
     c.gender_char as gender_char,
     c.death_char as death_char,
     c.realm_char as realm_char,
     t.dialog as dialog
FROM quotes t
LEFT JOIN movies m ON (m.id_movie = t.id_movie)
LEFT JOIN characters c ON (c.id_char = t.id_char)


   

