{{
    config(
        materialized='incremental',
        unique_key='snapshot_key',
        incremental_strategy='delete+insert',
        on_schema_change='append_new_columns'
    )
}}

WITH snapshots AS (
    SELECT
        {{ dbt_utils.generate_surrogate_key(['listing_id', 'scrape_id']) }} AS snapshot_key,
        listing_id,
        scrape_id,
        host_id,
        neighbourhood_group_cleansed,
        neighbourhood_cleansed,
        last_scraped,
        accommodates,
        price,
        availability_365,
        estimated_occupancy_l365d,
        estimated_revenue_l365d,
        number_of_reviews,
        number_of_reviews_ltm,
        reviews_per_month,
        review_scores_rating,
        review_scores_cleanliness,
        review_scores_location
    FROM {{ ref('stg_listings') }}
)

SELECT
    snapshot_key,
    listing_id,
    scrape_id,
    host_id,
    {{ dbt_utils.generate_surrogate_key(['neighbourhood_group_cleansed', 'neighbourhood_cleansed']) }} AS localization_key,
    YEAR(last_scraped) * 10000 + MONTH(last_scraped) * 100 + DAY(last_scraped) AS date_key,
    price,
    availability_365,
    estimated_occupancy_l365d,
    estimated_revenue_l365d,
    number_of_reviews,
    number_of_reviews_ltm,
    reviews_per_month,
    review_scores_rating,
    review_scores_cleanliness,
    review_scores_location,
    CASE
        WHEN price < 60 THEN 'LOW'
        WHEN price < 120 THEN 'MEDIUM'
        WHEN price < 250 THEN 'HIGH'
        ELSE 'PREMIUM'
    END AS price_category,
    estimated_revenue_l365d / NULLIF(accommodates, 0) AS revenue_per_guest
FROM snapshots
{% if is_incremental() %}
WHERE snapshot_key NOT IN (SELECT snapshot_key FROM {{ this }})
{% endif %}
