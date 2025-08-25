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
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_client_payments_stream', 'organization_prefunding_limits') }}
    where "_meta/op" != 'd'
)

select *
from final
