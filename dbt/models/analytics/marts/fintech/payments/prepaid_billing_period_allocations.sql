-- prepaid_billing_period_allocations

{{
  config(
    materialized = 'view',
    unique_key = 'prepaid_billing_period_allocation_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        prepaid_billing_period_allocation_id,

        -- IDs
        prepaid_billing_period_id,
        organization_id,
        legal_entity_id,

        -- Strings
        product_type,

        -- Numerics
        amount,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ ref('stg_deel_public__prepaid_billing_period_allocations') }}
)

select *
from final
