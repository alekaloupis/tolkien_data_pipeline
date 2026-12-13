-- ==============================================================================
-- Modelo: bronze_movie (Camada Bronze / Staging)
-- Descrição: Exposição direta da tabela bruta de filmes do universo Tolkien.
-- Fonte: raw_tolkien.raw_movies
-- Materialização: view (para evitar duplicação de armazenamento na Bronze).
-- Nota: Nenhuma transformação, limpeza ou deduplicação é aplicada aqui. 
--       Os dados chegam exatamente como estão na fonte original.
-- ==============================================================================


{{ config(materialized='view') }}

SELECT * FROM {{ source('raw_tolkien', 'raw_movies') }}
