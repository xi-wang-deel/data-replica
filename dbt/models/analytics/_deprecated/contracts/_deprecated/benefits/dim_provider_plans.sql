-- dim_provider_plans.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['eor', 'hourly'],
    enabled = False
) }}

with final as (
    select
        provider_plan_id,
        benefit_provider_id,

        is_enabled,
        price,
        name,

        created_at,
        updated_at
    from {{ ref('stg_deel_public__provider_plans') }}
)

select *
from final
