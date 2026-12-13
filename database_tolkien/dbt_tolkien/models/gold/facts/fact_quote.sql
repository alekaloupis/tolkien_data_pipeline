-- ==============================================================================
-- Modelo: fact_quote 
-- Camada: Gold (Fato)
-- Descrição: Tabela Fato de diálogos (quotes). Cruza os diálogos originais com as 
--            dimensões de personagens e filmes, enriquecendo os dados com atributos 
--            contextuais (nome do filme, raça do personagem, etc.).
-- Granularidade: 1 linha por diálogo (quote_key).
-- Fontes: silver_quote, dim_char, dim_movie
-- Materialização: table (persistido para performance em consultas analíticas).
-- ==============================================================================


{{config (materialized = 'table')}}

-- CTEs: Carregamento das tabelas base
with quotes  AS (
     SELECT * FROM {{ref ('silver_quote')}}
),
characters AS (
    SELECT * FROM {{ref('dim_char')}}
),
movies AS (
    SELECT * FROM {{ref('dim_movie')}} 
)

SELECT 
     -- Surrogate Key da Fato, baseada na chave natural da citação
     {{dbt_utils.generate_surrogate_key(['t.id_quote'])}} as quote_key,
     
     -- Chaves estrangeiras (Foreign Keys) para as dimensões
     m.movie_key as movie_key,  
     c.character_key as character_key,
     
     -- Atributos das tabelas dimensoes importados para a tabela fato para facilitar consultas 
     m.name_movie as name_movie,
     c.name_char as name_char,
     c.race_char as race_char,
     c.birth_char as birth_char,
     c.gender_char as gender_char,
     c.death_char as death_char,
     c.realm_char as realm_char,
     
     -- Métrica/Evento principal
     t.dialog as dialog
FROM quotes t
-- LEFT JOIN: Preserva todas as citações, mesmo que o filme ou personagem 
-- não existam nas dimensões (gerando NULLs nas chaves). Isso evita perda de dados.
LEFT JOIN movies m ON (m.id_movie = t.id_movie)
LEFT JOIN characters c ON (c.id_char = t.id_char)

   

