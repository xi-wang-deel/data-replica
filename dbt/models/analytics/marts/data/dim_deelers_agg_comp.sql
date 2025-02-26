-- dim_deelers_agg_comp.sql

{{
    config(
        materialized = 'view',
        database = env_var('SNOWFLAKE_ANALYTICS_DB'),
        schema = 'data_internal',
        tags = ['daily']
    )
}}


with final as (
 SELECT
    base_month,
    department_tier_2,
    department_tier_3,
    SUM(total_active_workers) AS headcount,
    SUM(total_worker_cost_usd_estimated) AS worker_cost_usd
from {{ ref('fact_workers_monthly_activity') }}
GROUP BY
    base_month,
    department_tier_2,
    department_tier_3
)

select * from final
