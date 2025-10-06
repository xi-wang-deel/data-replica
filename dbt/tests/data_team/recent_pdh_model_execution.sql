-- int_organization_product_features_usage_monthly is correctly incrementally reloaded if
-- stg_dbt_artifacts__model_executions is correctly updated.
-- If this test is failing make sure that there is no issue with the way stg_dbt_artifacts__model_executions is updated.
-- Having stg_dbt_artifacts__model_executions not updated for a long time will have an impact on the incremental
-- reload of int_organization_product_features_usage_monthly.

select
    'no dbt execution found for int_organization_product_features_usage_monthly in the last 48 hours' as error
where not exists (
    select 1
    from {{ ref('stg_dbt_artifacts__model_executions') }}
    where node_id = 'model.snowflake.int_organization_product_features_usage_monthly'
      and dbt_run_started_at > current_timestamp - interval '48 hours'
)
