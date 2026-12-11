{{ config(materialized='table') }}

SELECT
    CUSTOMER_ID,
    CUSTOMER_NAME,
    EMAIL,
    CITY

FROM {{ ref('stg_customer_email_validation') }}

WHERE EMAIL_STATUS = 'VALID'
