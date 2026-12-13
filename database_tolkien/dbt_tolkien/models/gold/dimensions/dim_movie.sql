{{config (materialized = 'table')}}
-- ==============================================================================
-- Modelo: dim_movie
-- Camada: Gold (Dimensional)
-- Descrição: Dimensão de filmes do universo Tolkien. Enriquecida com 
--            Surrogate Key (via dbt_utils)
-- Granularidade: 1 linha por filmes (movie_key).
-- Excluimos as linhas com os valores já agregados THE HOBBIT SERIES and THE LORD OF THE RING SERIES pois ja faremos essas agregacoes posteriormente nas tabelas mart
-- Fonte: silver_movie
-- Materialização: table (persistido para garantir performance em JOINs na camada de consumo).
-- ==============================================================================
SELECT 
	{{dbt_utils.generate_surrogate_key(['id_movie'])}} as movie_key,
	id_movie,
	case when name_movie = 'THE FELLOWSHIP OF THE RING' then  'THE LORD OF THE RING SERIES'
	 when name_movie = 'THE TWO TOWERS' then  'THE LORD OF THE RING SERIES'
	 when name_movie = 'THE RETURN OF THE KING' then  'THE LORD OF THE RING SERIES'
	 else 'THE HOBBIT SERIES' end as trilogy_name,
	name_movie, 
	runtime, 
	budget_millions, 
	boxoffice_millions,
	academy_award_noms, 
	academy_award_wins, 
	rotten_tomatoes_score
FROM {{ ref ('silver_movie') }}	 
where name_movie not in ('THE HOBBIT SERIES', 'THE LORD OF THE RINGS SERIES')
