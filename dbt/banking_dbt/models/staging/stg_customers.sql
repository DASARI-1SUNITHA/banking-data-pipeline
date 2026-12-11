{{ config(materialized='table') }}

WITH source_data AS (

    SELECT
        CUSTOMER_ID,
        CUSTOMER_NAME,
        EMAIL,
        CITY

    FROM {{ source('raw', 'customers') }}

),

cleaned_data AS (

    SELECT
        CUSTOMER_ID,

        NULLIF(TRIM(CUSTOMER_NAME), '') AS CUSTOMER_NAME,

        LOWER(TRIM(EMAIL)) AS EMAIL,

        TRIM(CITY) AS CITY

    FROM source_data

)

SELECT *
FROM cleaned_data
