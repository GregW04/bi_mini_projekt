SELECT
    neighbourhood_group,
    neighbourhood
FROM {{ source('extract', 'Neighbourhoods') }}
