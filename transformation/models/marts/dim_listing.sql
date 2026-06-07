{{
    config(
        materialized='incremental',
        unique_key='listing_id',
        incremental_strategy='delete+insert',
        on_schema_change='append_new_columns'
    )
}}

WITH source_data AS (
    SELECT
        listing_id,
        listing_name,
        property_type,
        room_type,
        accommodates,
        bathrooms,
        bedrooms,
        beds,
        minimum_nights,
        maximum_nights,
        instant_bookable,
        license,
        neighbourhood_group_cleansed,
        neighbourhood_cleansed,
        last_scraped
    FROM {{ ref('stg_listings') }}
    {% if is_incremental() %}
    WHERE last_scraped >= (
        SELECT COALESCE(MAX(s.last_scraped), '1900-01-01')
        FROM {{ ref('stg_listings') }} AS s
        WHERE EXISTS (
            SELECT 1 FROM {{ this }} AS d WHERE d.listing_id = s.listing_id
        )
    )
    {% endif %}
),

ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY listing_id ORDER BY last_scraped DESC) AS rn
    FROM source_data
)

SELECT
    listing_id,
    listing_name,
    property_type,
    room_type,
    accommodates,
    bathrooms,
    bedrooms,
    beds,
    minimum_nights,
    maximum_nights,
    instant_bookable,
    license,
    CASE
        WHEN minimum_nights BETWEEN 1 AND 2 THEN '1-2'
        WHEN minimum_nights BETWEEN 3 AND 6 THEN '3-6'
        WHEN minimum_nights BETWEEN 7 AND 13 THEN '7'
        WHEN minimum_nights >= 14 THEN '14+'
        ELSE '1-2'
    END AS stay_category,
    CASE
        WHEN bedrooms IS NULL OR bedrooms = 0 THEN 'Studio'
        WHEN bedrooms = 1 THEN '1'
        WHEN bedrooms = 2 THEN '2'
        WHEN bedrooms = 3 THEN '3'
        WHEN bedrooms >= 4 THEN '4+'
        ELSE 'Studio'
    END AS bedroom_category,
    {{ dbt_utils.generate_surrogate_key(['neighbourhood_group_cleansed', 'neighbourhood_cleansed']) }} AS localization_key
FROM ranked
WHERE rn = 1
