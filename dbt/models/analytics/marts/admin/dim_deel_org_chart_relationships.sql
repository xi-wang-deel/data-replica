-- dim_deel_org_chart_relationships.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'admin',
    tags = ['hourly']
) }}

with final as (
    select
        engage_org_profile_id,
        deel_work_email,
        manager_deel_work_email,
        work_relationship
    from {{ ref('int_deel_engage_deel_org_chart') }}
    where deel_work_email is not null
)

select *
from final
