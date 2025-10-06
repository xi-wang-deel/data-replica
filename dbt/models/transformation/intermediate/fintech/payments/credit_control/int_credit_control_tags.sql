-- int_credit_control_tags

{{
  config(
    materialized = 'table',
    unique_key = 'tag_record_id',
    schema = 'payments',
    tags = ['quicksync']
  )
}}

with final as (
    select
        -- IDs
        entities.tag_record_id,
        tags.tag_id,
        entities.tagger_profile_id,
        entities.organization_id,
        -- Strings
        tags.tag_key,
        tags.tag_label,
        -- Numerics
        tags.screening_cadence_in_hours,
        -- Booleans
        -- Dates
        -- Timestamps
        entities.created_at,
        entities.updated_at
        -- Semi-structured data
    from {{ ref('stg_deel_credit_control__credit_control_tags') }} as tags
        inner join {{ ref('stg_deel_credit_control__entity_credit_control_tags') }} as entities
            on tags.tag_id = entities.tag_id
)

select *
from final
