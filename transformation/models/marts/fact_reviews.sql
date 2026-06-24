{{
    config(
        materialized='incremental',
        unique_key='review_id',
        incremental_strategy='delete+insert',
        on_schema_change='append_new_columns'
    )
}}

SELECT
    review_id,
    listing_id,
    reviewer_id,
    YEAR(review_date) * 10000 + MONTH(review_date) * 100 + DAY(review_date) AS date_key,
    sentiment,
    LEN(comments_english) AS comment_length
FROM {{ ref('stg_reviews') }}
{% if is_incremental() %}
WHERE YEAR(review_date) * 10000 + MONTH(review_date) * 100 + DAY(review_date) >= (
    SELECT COALESCE(MAX(date_key), 0) FROM {{ this }}
)
{% endif %}
