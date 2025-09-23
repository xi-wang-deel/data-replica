-- stg_deel_public__hris_positions.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'hris_position_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as hris_position_id,
        hris_profile_id,
        hris_team_id,
        role_id,

        -- Strings

        -- Numerics

        -- Booleans
        supportive as is_supportive,

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_public_stream', 'hris_positions') }}
    where
        "_meta/op" != 'd'
)

select *
from final
