SELECT
    r.review_id,
    CAST(FORMAT(r.review_date, 'yyyyMMdd') AS INT) AS date_id,
    r.listing_id,
    r.reviewer_id,
    r.sentiment
FROM {{ ref('stg_reviews') }} r
