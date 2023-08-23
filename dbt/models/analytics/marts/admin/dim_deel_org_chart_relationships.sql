-- dim_deel_org_chart_relationships.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'admin',
    tags = ['hourly']
) }}

with final as (
    select
        hris_relationship_id,
        parent_profile_id,
        parent_profile_work_email,
        child_profile_id,
        child_profile_work_email,
        organization_id,
        name as relationship_type,
        created_at,
        updated_at
    from {{ ref('int_deel_hr__hris_relationships') }}
    where organization_id = '3536'
)

select *
from final
