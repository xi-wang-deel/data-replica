-- stg_ashby_deel__archive_reasons.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'ashby_deel',
    tags = ['people','ashby']
  )
}}

with final as (
    select
        -- IDs
        archive_reason_id,
        organization_id,
        imported_id,
        built_in_id,

        -- Strings
        reason_type,
        archive_reason_text,

        -- Booleans
        is_archived,

        -- Timestamps
        archive_reason_created_at,
        archive_reason_updated_at

    from
        {{ source('shares', 'archive_reason') }}
)

select *
from final
