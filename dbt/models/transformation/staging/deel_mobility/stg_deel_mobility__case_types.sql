-- stg_deel_mobility__case_types.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_mobility',
    unique_key = '',
    tags = ['hourly']
  )
}}


with final as (
    select
        -- IDs
        id as case_type_id,

        -- Strings
        friendly_name as case_type_friendly_name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_mobility_stream', 'case_types') }}
    where
        "_meta/op" != 'd'
)

select *
from final
