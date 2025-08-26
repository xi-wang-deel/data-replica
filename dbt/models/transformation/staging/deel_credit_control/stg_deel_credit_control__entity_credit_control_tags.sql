-- stg_deel_credit_control__entity_credit_control_tags

{{
  config(
    materialized = 'view',
    schema = 'deel_credit_control',
    tags = ['quicksync']
  )
}}

with final as (
    select
        -- IDs
        id as tag_record_id,
        tag_id,
        tagger_id as tagger_profile_id,
        organization_id,
        -- Strings
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at
        -- Semi-structured data
    from
        {{ source('deel_credit_control_stream', 'entity_credit_control_tags') }}
    where "_meta/op" != 'd'
)

select *
from final
