-- stg_deel_mobility__petition_ai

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
        id as petition_ai_id,

        -- IDs
        case_id,

        -- Strings
        status,
        name,

        -- Numerics

        -- Booleans
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        last_generated_at::timestamp_tz as last_generated_at,
        deleted_at::timestamp_tz as deleted_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_mobility_stream', 'petition_ai') }}
    where "_meta/op" != 'd'
)

select *
from final
