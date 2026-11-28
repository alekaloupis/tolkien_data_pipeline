{{ config(materialized='table') }}

with tabela1 AS(
select 
UPPER(_id) as id_char,
case
	when name = 'Éothain' and _id = '5cdbe73516d496d2c2940848' then 'ÉOTHAIN (MOVIE CHARACTER)'
	when name = 'Morwen' and _id = '5cd99d4bde30eff6ebccfdae' then 'MORWEN (HOUSE OF THE BEOR)'
	when name = 'Morwen' and _id = '5cdbe1e17ed9587226e7949d' then 'MORWEN (MOVIE CHARACTER)'
	when name = 'Vairë' and _id = '5cdbdecb6dc0baeae48cfaae' then  'VAIRË(AINUR)'
	when name = 'Valandil' and _id = '5cd99d4bde30eff6ebccfe41' then 'VALANDIL (THIRD HIGH KING OF ARNOR)'
	else UPPER(name)
end as name_char,
case
	when race is null then 'UNKNOWN'
	else UPPER (race)
end as race_char,
case
	when birth is null then 'UNKNOWN'
	else UPPER (birth)
end as birth_char,
case 
	when gender is null then 'UNKNOWN'
	else UPPER(gender)
end as gender_char,
case 
	when death is null then 'UNKNOWN'
	else UPPER (death)
end as death_char,
case 
	when hair is null then 'UNKNOWN'
	else UPPER (hair)
end as hair_char,
case 
	when realm is null then 'UNKNOWN'
	else UPPER (realm)
end as realm_char,
UPPER(spouse) as spouse_char
from  {{ ref('bronze_char') }}
where _id 
not in (
'5cdbdf807ed9587226e7949c', '5cd99d4bde30eff6ebccfd2d',
'5cd99d4bde30eff6ebccfe53', '5cd99d4bde30eff6ebccfd9c',
'5cdbdecb6dc0baeae48cfa71', '5cd99d4bde30eff6ebccfe55',
'5cd9d576844dc4c55e47afee', '5cd99d4bde30eff6ebccfe74', 
'5cd99d4bde30eff6ebccfe89', '5cdbdecb6dc0baeae48cfa40'
)
),
tabela2 as (
select
id_char,
name_char,
tratamento_coluna_raca(race_char) as race_char,
tratamento_coluna_birth(birth_char) as birth_char,
tratamento_coluna_gender(gender_char) as gender_char,
tratamento_coluna_death(death_char) as death_char,
tratamento_coluna_hair(hair_char) as hair_char,
tratamento_coluna_realm(realm_char) as realm_char,
tratamento_coluna_spouse(spouse_char) as spouse_char
from tabela1
)
select * from tabela2