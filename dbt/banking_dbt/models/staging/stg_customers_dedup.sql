{{ config(materialized='table') }}

WITH ranked_customers AS (

    SELECT
        CUSTOMER_ID,
        CUSTOMER_NAME,
        EMAIL,
        CITY,

        ROW_NUMBER() OVER (
            PARTITION BY CUSTOMER_ID
            ORDER BY CUSTOMER_ID
        ) AS ROW_NUM

    FROM {{ ref('stg_customers') }}

)

SELECT
    CUSTOMER_ID,
    CUSTOMER_NAME,
    EMAIL,
    CITY

FROM ranked_customers
WHERE ROW_NUM = 1
