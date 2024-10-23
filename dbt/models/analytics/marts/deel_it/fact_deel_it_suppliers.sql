-- fact_deel_it_suppliers.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['hofy'],
) }}

with final as (

    select

        -- ids
        id,

        -- strings
        allowed_currencies,
        countries,
        legal_name,
        payment_term,
        primary_currency,
        supplier_billing_country_code,
        supplier_billing_country_name,
        supplier_name,
        supplier_type,

        -- numerics
        credit_limit_amount,

        -- booleans
        unlimited_credit,

        -- dates
        created_at

    from {{ ref('stg_hofy_s3__suppliers') }}

)

select * from final
