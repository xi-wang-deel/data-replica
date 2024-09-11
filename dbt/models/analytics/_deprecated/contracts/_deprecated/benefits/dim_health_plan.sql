-- dim_health_plan.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['eor', 'hourly'],
    enabled = False
) }}

with final as (
    select
        id as health_plan_id,
        health_plan_group_id,
        name,
        price,
        currency,
        index,
        is_enabled,
        created_at,
        updated_at
    from {{ source('deel_public', 'health_plans') }} -- selecting from source because these tables are deprecated
    where _fivetran_deleted = false
)

select *
from final
