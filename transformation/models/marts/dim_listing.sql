WITH ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY listing_id
            ORDER BY last_scraped DESC, scrape_id DESC
        ) AS row_num
    FROM {{ ref('stg_listings') }}
)
SELECT
    listing_id,
    COALESCE(listing_name, 'UNKNOWN') AS listing_name,
    property_type,
    room_type,
    accommodates,
    bathrooms,
    bedrooms,
    beds,
    minimum_nights,
    maximum_nights,
    instant_bookable,
    COALESCE(license, 'UNKNOWN') AS license,
    CASE
        WHEN minimum_nights <= 2 THEN '1-2'
        WHEN minimum_nights <= 6 THEN '3-6'
        WHEN minimum_nights <= 13 THEN '7'
        ELSE '14+'
    END AS stay_category,
    CASE
        WHEN COALESCE(bedrooms, 0) = 0 THEN 'Studio'
        WHEN bedrooms = 1 THEN '1'
        WHEN bedrooms = 2 THEN '2'
        WHEN bedrooms = 3 THEN '3'
        ELSE '4+'
    END AS bedroom_category
FROM ranked
WHERE row_num = 1
