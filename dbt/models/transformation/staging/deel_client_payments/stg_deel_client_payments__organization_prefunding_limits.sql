-- stg_deel_client_payments__organization_prefunding_limits

{{
  config(
    materialized = 'view',
    schema = 'deel_client_payments',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        id as prefunding_limit_id,
        organization_id,

        -- Strings
        currency,

        -- Numerics
        max_amount,

        -- Booleans

        -- Dates
        date_trunc('month', dateadd('day', 1, last_day(current_date()))) as month,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced,

        -- Semi-structured data

        -- Other

    from {{ source('deel_client_payments', 'organization_prefunding_limits') }}
    where _fivetran_deleted = false
)

select *
from final
