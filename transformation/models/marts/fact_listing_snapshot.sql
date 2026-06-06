SELECT
    l.listing_id,
    l.scrape_id,
    CAST(FORMAT(l.last_scraped, 'yyyyMMdd') AS INT) AS date_id,
    l.host_id,
    l.neighbourhood_cleansed AS localization_id,
    l.price,
    l.estimated_revenue_l365d,
    l.estimated_occupancy_l365d,
    l.availability_365,
    l.number_of_reviews,
    l.number_of_reviews_ltm,
    l.reviews_per_month,
    l.review_scores_rating,
    l.review_scores_cleanliness,
    l.review_scores_location,
    l.host_listings_count,
    l.host_acceptance_rate,
    l.minimum_nights,
    l.maximum_nights,
    CASE
        WHEN l.price < 50 THEN 'LOW'
        WHEN l.price < 150 THEN 'MEDIUM'
        WHEN l.price < 300 THEN 'HIGH'
        ELSE 'PREMIUM'
    END AS price_category,
    CAST(
        l.estimated_revenue_l365d / NULLIF(l.accommodates, 0) AS DECIMAL(12, 2)
    ) AS revenue_per_guest
FROM {{ ref('stg_listings') }} l
