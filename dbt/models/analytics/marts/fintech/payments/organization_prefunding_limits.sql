-- organization_prefunding_limits

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        prefunding_limit_id,
        organization_id,

        -- Strings
        currency,

        -- Numerics
        max_amount,

        -- Booleans

        -- Dates
        month,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced,

        -- Semi-structured data

        -- Other

    from {{ ref('stg_deel_client_payments__organization_prefunding_limits') }}
)

select *
from final
    