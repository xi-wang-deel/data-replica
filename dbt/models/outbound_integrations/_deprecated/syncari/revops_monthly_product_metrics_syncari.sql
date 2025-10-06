{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'syncari',
    tags = ['hourly'],
    enabled = false
) }}

select
    {{ dbt_utils.star(ref('export_deel_snowflake__revops_monthly_product_metrics_snapshot'), except=['dbt_scd_id', 'dbt_updated_at', 'dbt_valid_from', 'dbt_valid_to', 'revenue_usd']) }},
    dbt_valid_from as updated_at
from {{ ref('export_deel_snowflake__revops_monthly_product_metrics_snapshot') }}
where dbt_valid_to is null
