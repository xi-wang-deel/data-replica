-- dim_health_plan_groups.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['eor', 'hourly'],
    enabled = False
) }}

with final as (
    select
        id as health_plan_group_id,
        health_provider_id,
        name,
        index,
        created_at,
        updated_at
    from {{ source('deel_public', 'health_plan_groups') }} -- selecting from source because these tables are deprecated
    where _fivetran_deleted = false
)

select *
from final
