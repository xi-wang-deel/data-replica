-- dim_team_profiles.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['postgres_rds_dimensions', 'hourly']
) }}

with final as (
    select
        -- IDs
        profile_id,
        team_id,
        organization_id,

        -- Strings
        role,
        approver,
        name,
        email,

        -- Booleans
        has_item_approver,
        has_item_adjuster,

        -- Timestamps
        _fivetran_deleted,
        _fivetran_synced
    from {{ ref('int_team_profiles') }}
)

select *
from final
