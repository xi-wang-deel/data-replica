-- dim_payment_beneficiaries.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly', 'fintech']
) }}

with final as (
    select
        -- IDs
        beneficiary_id,
        client_ref,
        profile_id,
        hris_profile_id,
        -- Strings
        beneficiary_name,
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at,
        updated_at
        -- Semi-structured data
    from {{ ref('stg_deel_payments__beneficiaries') }}
)

select *
from final
