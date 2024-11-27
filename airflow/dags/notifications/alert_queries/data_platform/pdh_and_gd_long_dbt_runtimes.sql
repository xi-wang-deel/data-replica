with recent_executions as (
    select
        n.NODE_NAME,
        round(TOTAL_RUN_TIME_SECONDS_SNOWFLAKE / 60) as run_time_minutes,
        ex.SNOWFLAKE_QUERY_ID,
        ex.WAREHOUSE_NAME,
        ex.WAREHOUSE_SIZE
    from analytics.data_internal.fact_dbt_model_executions as ex
             inner join transformation.stg_dbt_manifest_deel.stg_dbt_manifest_deel__nodes as n on ex.NODE_ID = n.NODE_ID
    where true
      and n.RESOURCE_TYPE = 'model'
      and ex.STATUS = 'success'
      and ex.DBT_RUN_STARTED_AT >= current_date - interval '7 days'
      and (array_contains('product_data_hub'::variant, ex.TAGS) or array_contains('golden_deel'::variant, ex.TAGS))
    )

select
    NODE_NAME,
    max(run_time_minutes)                        as max_runtime,
    round(avg(run_time_minutes))                 as avg_runtime,
    max_by(SNOWFLAKE_QUERY_ID, run_time_minutes) as SNOWFLAKE_QUERY_ID,
    max_by(WAREHOUSE_NAME, run_time_minutes)     as WAREHOUSE_NAME,
    max_by(WAREHOUSE_SIZE, run_time_minutes)     as WAREHOUSE_SIZE
from recent_executions
group by NODE_NAME
having avg_runtime > 22
