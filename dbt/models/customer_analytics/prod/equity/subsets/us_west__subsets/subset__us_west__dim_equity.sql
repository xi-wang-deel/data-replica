-- subset__us_west__dim_immigration_cases.sql.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_equity',
    tags = ['ddd', 'ddd_subset'],
    enabled = False
    )
}}


{{ dynamic_table_secure_filter('dim_equity_source', 'us-west') }}
