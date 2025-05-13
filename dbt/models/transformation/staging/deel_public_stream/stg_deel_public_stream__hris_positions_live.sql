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
        -- Primary Key
        id as hris_position_id,

        -- IDs
        role_id,
        organization_id,
        hris_profile_id,
        hris_team_id,

        -- Strings
        "_meta/op" as meta_op,

        -- Numerics

        -- Booleans
        supportive,

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        flow_published_at,
        created_at,
        updated_at

    from {{ source('deel_public_stream', 'hris_positions_live') }}
    where "_meta/op" != 'd'
)

select *
from final
