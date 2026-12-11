
{{ config(
    materialized='incremental',
    unique_key='ORDER_ID',
    incremental_strategy='merge'
) }}

SELECT
    t.ORDER_ID,
    t.CUSTOMER_ID,
    t.ORDER_AMOUNT,
    t.ORDER_STATUS,
    t.ORDER_DATE,
    c.CUSTOMER_REFERENCE_STATUS,

    CASE
        WHEN t.VALIDATION_STATUS IS NULL
            OR t.VALIDATION_STATUS != 'VALID'
            THEN 'INVALID'

        WHEN c.CUSTOMER_REFERENCE_STATUS = 'INVALID_CUSTOMER'
            THEN 'INVALID'

        ELSE 'VALID'
    END AS TRANSACTION_VALIDATION_STATUS

FROM {{ ref('stg_transaction_validation') }} t

LEFT JOIN {{ ref('stg_transaction_customer_check') }} c
    ON t.ORDER_ID = c.ORDER_ID

{% if is_incremental() %}
WHERE t.ORDER_ID > (
    SELECT COALESCE(MAX(ORDER_ID), 0)
    FROM {{ this }}
)
{% endif %}
