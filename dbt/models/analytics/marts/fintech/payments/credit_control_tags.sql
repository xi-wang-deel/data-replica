-- credit_control_tags

{{
  config(
    materialized = 'table',
    unique_key = 'tag_record_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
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
        -- Booleans
        -- Dates
        -- Timestamps
        entities.created_at,
        entities.updated_at
        -- Semi-structured data
    from {{ ref('stg_deel_credit_control__credit_control_tags') }} as tags
        inner join {{ ref('stg_deel_credit_control__entity_credit_control_tags') }} as entities
            on tags.tag_id = entities.tag_id
    group by all
)

select *
from final
