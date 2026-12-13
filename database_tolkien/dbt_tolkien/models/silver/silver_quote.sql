-- ==============================================================================
-- Modelo: silver_quote
-- Camada: Silver (Cleansed / Intermediate)
-- Descrição: Tabela de filmes limpa, padronizada e enriquecida. 
-- Aplicação de funções para transformar os nomes das colunas, colunas renomeadas, arredondar valores para facilitar as analises futuras
-- Granularidade: 1 linha por filme (id_movie).
-- Fonte: bronze_quote
-- Materialização: table (persistido para garantir performance na camada Gold).
-- ==============================================================================


{{ config(materialized='table') }}

-- CTE 1 (UNICA) = Alteração no id de dois personagens para garantir os joins com a tabela de personagens 
-- Esses personagens que alteramos o id estavam duplicados na tabela de personagens
-- Como o registro do dialogo foi feito nos ids descartados, fizemos o ajuste no id

with tabela1 as(
select 
_id,
movie,
case when characters = '5cd9d576844dc4c55e47afee' then '5cdbdecb6dc0baeae48cfaa6'
	 when characters = '5cdbdecb6dc0baeae48cfa40' then '5cdbdecb6dc0baeae48cfa41'
	 else characters end as characters,
dialog
from {{ ref('bronze_quote') }}
)
select
UPPER(_id) as id_quote,
UPPER(movie) as id_movie, 
UPPER(characters) as id_char,
UPPER(dialog) as dialog
from tabela1






