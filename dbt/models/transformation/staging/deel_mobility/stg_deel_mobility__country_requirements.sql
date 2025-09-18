-- stg_deel_mobility__country_requirements.sql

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
        id as country_requirement_id,

        -- Strings
        country_code as country,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_mobility_stream', 'country_requirements') }}
    where
        "_meta/op" != 'd'
)

select *
from final
