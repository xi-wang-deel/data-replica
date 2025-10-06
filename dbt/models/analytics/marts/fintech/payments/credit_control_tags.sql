-- credit_control_tags

{{
  config(
    materialized = 'view',
    unique_key = 'tag_record_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['quicksync']
  )
}}

with final as (
    select
        -- IDs
        tag_record_id,
        tag_id,
        tagger_profile_id,
        organization_id,
        -- Strings
        tag_key,
        tag_label,
        -- Numerics
        screening_cadence_in_hours,
        -- Booleans
        -- Dates
        -- Timestamps
        created_at,
        updated_at
        -- Semi-structured data
    from {{ ref('int_credit_control_tags') }}
)

select *
from final
