{{ config(materialized='table') }}

SELECT
    CUSTOMER_ID,

    COUNT(ORDER_ID) AS TOTAL_ORDERS,

    SUM(ORDER_AMOUNT) AS TOTAL_ORDER_AMOUNT,

    AVG(ORDER_AMOUNT) AS AVERAGE_ORDER_AMOUNT,

    SUM(
        CASE
            WHEN ORDER_STATUS = 'COMPLETED'
            THEN ORDER_AMOUNT
            ELSE 0
        END
    ) AS COMPLETED_AMOUNT,

    SUM(
        CASE
            WHEN ORDER_STATUS = 'PENDING'
            THEN 1
            ELSE 0
        END
    ) AS PENDING_ORDERS

FROM {{ ref('fact_transactions') }}

WHERE TRANSACTION_VALIDATION_STATUS = 'VALID'

GROUP BY CUSTOMER_ID
