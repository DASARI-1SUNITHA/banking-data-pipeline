{{ config(materialized='table') }}

SELECT
    CUSTOMER_ID,
    CUSTOMER_NAME,
    EMAIL,
    CITY,

    CASE
        WHEN EMAIL IS NULL OR TRIM(EMAIL) = ''
            THEN 'MISSING'
        WHEN NOT REGEXP_LIKE(EMAIL, '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
            THEN 'INVALID'
        ELSE 'VALID'
    END AS EMAIL_STATUS

FROM {{ ref('stg_customers_dedup') }}
