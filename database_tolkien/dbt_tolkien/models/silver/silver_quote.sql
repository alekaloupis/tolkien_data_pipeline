{{ config(materialized='table') }}

/*Uma query que serve apenas para alterarmos o nome das colunas e alterar os registros dos 
personagens Snaga e Witch King of Angmar pois como estavam duplicados, deletamos uma versao deles da 
tabela de personagens*/

/*Entao para que nas proximas camadas os joins funcionem os ids de personagem no qual estao registrados os dialogos 
dialogos precisam estar compativeis com os ids presentes na tabela de personagens*/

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






