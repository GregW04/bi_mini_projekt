WITH ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY id, scrape_id
            ORDER BY last_scraped DESC
        ) AS row_num
    FROM {{ source('extract', 'Listings') }}
)
SELECT
    CAST(id AS BIGINT) AS listing_id,
    CAST(scrape_id AS BIGINT) AS scrape_id,
    CAST(last_scraped AS DATE) AS last_scraped,
    CAST(host_id AS BIGINT) AS host_id,
    host_name,
    CAST(host_since AS DATE) AS host_since,
    host_response_time,
    CAST(host_response_rate AS DECIMAL(5, 2)) AS host_response_rate,
    CAST(host_acceptance_rate AS DECIMAL(5, 2)) AS host_acceptance_rate,
    CAST(host_is_superhost AS BIT) AS host_is_superhost,
    CAST(host_listings_count AS INT) AS host_listings_count,
    CAST(host_total_listings_count AS INT) AS host_total_listings_count,
    CAST(host_has_profile_pic AS BIT) AS host_has_profile_pic,
    CAST(host_identity_verified AS BIT) AS host_identity_verified,
    COALESCE(neighbourhood_cleansed, 'UNKNOWN') AS neighbourhood_cleansed,
    COALESCE(neighbourhood_group_cleansed, 'UNKNOWN') AS neighbourhood_group_cleansed,
    CAST(latitude AS DECIMAL(9, 6)) AS latitude,
    CAST(longitude AS DECIMAL(9, 6)) AS longitude,
    COALESCE(property_type, 'UNKNOWN') AS property_type,
    COALESCE(room_type, 'UNKNOWN') AS room_type,
    CAST(accommodates AS INT) AS accommodates,
    CAST(bathrooms AS DECIMAL(4, 1)) AS bathrooms,
    CAST(bedrooms AS DECIMAL(4, 1)) AS bedrooms,
    CAST(beds AS DECIMAL(4, 1)) AS beds,
    CAST(price AS DECIMAL(10, 2)) AS price,
    CAST(minimum_nights AS INT) AS minimum_nights,
    CAST(maximum_nights AS INT) AS maximum_nights,
    CAST(instant_bookable AS BIT) AS instant_bookable,
    license,
    CAST(availability_365 AS INT) AS availability_365,
    CAST(estimated_occupancy_l365d AS INT) AS estimated_occupancy_l365d,
    CAST(estimated_revenue_l365d AS DECIMAL(12, 2)) AS estimated_revenue_l365d,
    CAST(number_of_reviews AS INT) AS number_of_reviews,
    CAST(number_of_reviews_ltm AS INT) AS number_of_reviews_ltm,
    CAST(reviews_per_month AS DECIMAL(8, 2)) AS reviews_per_month,
    CAST(review_scores_rating AS DECIMAL(4, 2)) AS review_scores_rating,
    CAST(review_scores_cleanliness AS DECIMAL(4, 2)) AS review_scores_cleanliness,
    CAST(review_scores_location AS DECIMAL(4, 2)) AS review_scores_location,
    name AS listing_name
FROM ranked
WHERE row_num = 1
