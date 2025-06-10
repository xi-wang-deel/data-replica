-- dim_payments_method_validations.sql

{{
  config(
    materialized = 'view',
    unique_key = 'payment_method_validation_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        payment_method_validation_id,
        payment_method_uuid,

        -- Strings
        type,
        status,
        verification_category,
        verification_status,

        -- Numerics
        verification_score,

        -- Booleans

        -- Dates

        -- Timestamps
        validated_at

        -- Semi-structured data
    from {{ ref('stg_deel_payments__method_validations') }}
)

select *
from final
