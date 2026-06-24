WITH ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY id
            ORDER BY [date] DESC
        ) AS row_num
    FROM {{ source('extract', 'Reviews') }}
)
SELECT
    CAST(id AS BIGINT) AS review_id,
    CAST(listing_id AS BIGINT) AS listing_id,
    CAST([date] AS DATE) AS review_date,
    CAST(reviewer_id AS BIGINT) AS reviewer_id,
    COALESCE(reviewer_name, 'Unknown') AS reviewer_name,
    comments_english,
    CAST(sentiment_index AS SMALLINT) AS sentiment
FROM ranked
WHERE row_num = 1
