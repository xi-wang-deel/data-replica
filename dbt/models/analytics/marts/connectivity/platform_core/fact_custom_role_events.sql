-- fact_custom_role_events.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'platform',
    tags = ['bi_daily']
) }}

with final as (

    select
        event_id,
        organization_id,
        profile_id,
        team_id,
        role_id,
        event_type,
        role_name,
        role_scope,
        role_type,
        role_description,
        permissions,
        event_created_at

    from {{ ref('int_custom_roles') }}

)

select *
from final
