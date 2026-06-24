{{
    config(
        materialized='incremental',
        unique_key='reviewer_id',
        incremental_strategy='delete+insert',
        on_schema_change='append_new_columns'
    )
}}

WITH source_data AS (
    SELECT
        reviewer_id,
        reviewer_name,
        review_date
    FROM {{ ref('stg_reviews') }}
    {% if is_incremental() %}
    WHERE review_date >= (
        SELECT COALESCE(MAX(s.review_date), '1900-01-01')
        FROM {{ ref('stg_reviews') }} AS s
        WHERE EXISTS (
            SELECT 1 FROM {{ this }} AS d WHERE d.reviewer_id = s.reviewer_id
        )
    )
    {% endif %}
),

ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY reviewer_id ORDER BY review_date DESC) AS rn
    FROM source_data
)

SELECT
    reviewer_id,
    reviewer_name
FROM ranked
WHERE rn = 1
