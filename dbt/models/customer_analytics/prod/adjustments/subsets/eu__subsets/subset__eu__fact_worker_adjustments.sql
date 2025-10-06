-- subset__eu__fact_worker_adjustments.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_adjustments',
    tags = ['ddd', 'ddd_subset'],
    enabled = False
    )
}}


{{ dynamic_table_secure_filter('fact_worker_adjustments_source', 'eu-west') }}
