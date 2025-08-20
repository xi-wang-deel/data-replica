-- stg_deel_public__plugin_seat_usages

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as plugin_seat_usage_id,

        -- IDs
        invoice_id,
        organization_id,

        -- Strings
        package_type,

        -- Numerics
        max_platform_seats,
        min_seats,
        total_seats,
        max_legacy_seats,

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        created_at,
        period_end_date,
        updated_at,
        period_start_date,
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_public', 'plugin_seat_usages') }}
    where _fivetran_deleted = false
)

select *
from final
