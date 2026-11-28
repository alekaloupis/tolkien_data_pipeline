{{ config(materialized='view') }}

SELECT * FROM {{ source('raw_tolkien', 'raw_movies') }}