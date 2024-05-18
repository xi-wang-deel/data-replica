-- scope_of_work.sql
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_framework',
    tags = ['daily']
) }}


with final as (
    select
        -- IDs
        scope_of_work_id,
        team_id,
        profile_id,
        creator_profile_id,
        updater_profile_id,

        -- Strings
        title,
        content,

        -- Timestamps
        created_at,
        updated_at

    from {{ ref('stg_deel_public__scopes') }}
)


select *
from final
