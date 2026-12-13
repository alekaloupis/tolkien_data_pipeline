-- ==============================================================================
-- Modelo: bronze_char (Camada Bronze / Staging)
-- Descrição: Exposição direta da tabela bruta de personagens do universo Tolkien.
-- Fonte: raw_tolkien.raw_char
-- Materialização: view (para evitar duplicação de armazenamento na Bronze).
-- Nota: Nenhuma transformação, limpeza ou deduplicação é aplicada aqui. 
--       Os dados chegam exatamente como estão na fonte original.
-- ==============================================================================


{{ config(materialized='view') }}

SELECT * FROM {{ source('raw_tolkien', 'raw_char') }}
