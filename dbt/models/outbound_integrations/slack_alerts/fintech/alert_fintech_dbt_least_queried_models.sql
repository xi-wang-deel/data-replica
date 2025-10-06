-- alert_fintech_dbt_least_queried_models

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

select
    db as database,
    table_schema,
    table_name,
    count(*) as query_count
from {{ ref('snowflake_table_usage') }}
where
    table_schema in (
        'FINANCE', 'PAYMENTS', 'TREASURY',--mart
        'FINTECH',--intermediate
        'RPT_PAYMENTS', 'RPT_FINANCE', 'RPT_TREASURY'--reporting
    )
    --table_name = 'RPT_LARGE_ADHOC_PAYMENTS'
    and query_start_time >= current_date - 90
    and is_human_user
group by all
order by 4 asc
limit 10
