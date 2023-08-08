-- dim_automation_rule.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform']
) }}

with final as (
    select
        automation_rule_id,
        name,
        type,
        is_active
    from
        {{ ref('stg_deel_public__automation_rules') }}
)

select *
from final
