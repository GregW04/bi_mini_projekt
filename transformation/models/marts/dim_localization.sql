WITH listing_locations AS (
    SELECT
        neighbourhood_cleansed,
        neighbourhood_group_cleansed,
        AVG(latitude) AS avg_latitude,
        AVG(longitude) AS avg_longitude
    FROM {{ ref('stg_listings') }}
    GROUP BY neighbourhood_cleansed, neighbourhood_group_cleansed
)
SELECT
    ll.neighbourhood_cleansed AS localization_id,
    ll.neighbourhood_cleansed AS neighbourhood,
    COALESCE(n.neighbourhood_group, ll.neighbourhood_group_cleansed, 'UNKNOWN') AS neighbourhood_group,
    CAST(ll.avg_latitude AS DECIMAL(9, 6)) AS avg_latitude,
    CAST(ll.avg_longitude AS DECIMAL(9, 6)) AS avg_longitude
FROM listing_locations ll
LEFT JOIN {{ ref('stg_neighbourhoods') }} n
    ON ll.neighbourhood_cleansed = n.neighbourhood
