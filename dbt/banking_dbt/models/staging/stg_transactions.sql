
{{ config(materialized='table') }}

WITH source_data AS (

    SELECT
        ORDER_ID,
        CUSTOMER_ID,
        ORDER_AMOUNT,
        UPPER(TRIM(ORDER_STATUS)) AS ORDER_STATUS,
        ORDER_DATE,

        ROW_NUMBER() OVER (
            PARTITION BY ORDER_ID
            ORDER BY ORDER_DATE DESC
        ) AS ROW_NUM

    FROM {{ source('raw', 'orders') }}

)

SELECT
    ORDER_ID,
    CUSTOMER_ID,
    ORDER_AMOUNT,
    ORDER_STATUS,
    ORDER_DATE

FROM source_data
WHERE ROW_NUM = 1

