-- stg_deel_mobility__case_dates

{{
  config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id,

        -- IDs
        case_id,
        organization_id,

        -- Strings
        type,
        details,
        name,

        -- Numerics

        -- Booleans
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        deleted_at::timestamp_tz as deleted_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at,
        due_date::timestamp_tz as due_date

        -- Semi-structured data

        -- Other

    from {{ source('deel_mobility_stream', 'case_dates') }}
    where "_meta/op" != 'd'
)

select *
from final
