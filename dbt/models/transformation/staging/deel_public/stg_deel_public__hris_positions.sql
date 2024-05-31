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
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_public', 'hris_positions') }}
    where
        _fivetran_deleted = false
)

select *
from final
