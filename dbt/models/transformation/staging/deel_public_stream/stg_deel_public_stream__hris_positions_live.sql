-- stg_deel_public_stream__hris_positions_live

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source']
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
        updated_at

    from {{ source('deel_public_stream', 'hris_positions_live') }}
    where "_meta/op" != 'd'
)

select *
from final
