-- ==============================================================================
-- Modelo: bronze_quote (Camada Bronze / Staging)
-- Descrição: Exposição direta da tabela bruta de dialogos dos filmes da trilogia Senhor dos Anéis.
-- Fonte: raw_tolkien.raw_quote
-- Materialização: view (para evitar duplicação de armazenamento na Bronze).
-- Nota: Nenhuma transformação, limpeza ou deduplicação é aplicada aqui. 
--       Os dados chegam exatamente como estão na fonte original.
-- ==============================================================================

{{ config(materialized='view') }}

SELECT * FROM {{ source('raw_tolkien', 'raw_quote') }}
