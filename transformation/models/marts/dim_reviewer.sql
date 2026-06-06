WITH ranked AS (
    SELECT
        reviewer_id,
        reviewer_name,
        ROW_NUMBER() OVER (
            PARTITION BY reviewer_id
            ORDER BY reviewer_name
        ) AS row_num
    FROM {{ ref('stg_reviews') }}
)
SELECT
    reviewer_id,
    COALESCE(reviewer_name, 'UNKNOWN') AS reviewer_name
FROM ranked
WHERE row_num = 1
