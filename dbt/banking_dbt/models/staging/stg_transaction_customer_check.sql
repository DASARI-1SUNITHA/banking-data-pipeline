{{ config(materialized='table') }}

SELECT
    t.ORDER_ID,
    t.CUSTOMER_ID,
    t.ORDER_AMOUNT,
    t.ORDER_STATUS,
    t.ORDER_DATE,

    CASE
        WHEN c.CUSTOMER_ID IS NULL THEN 'INVALID_CUSTOMER'
        ELSE 'VALID_CUSTOMER'
    END AS CUSTOMER_REFERENCE_STATUS

FROM {{ ref('stg_transaction_validation') }} t

LEFT JOIN {{ ref('stg_customers_dedup') }} c
    ON t.CUSTOMER_ID = c.CUSTOMER_ID
