-- subset__us_west__dim_time_tracking_schedules.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_time_tracking',
    tags = ['ddd', 'ddd_subset'],
    enabled = False
    )
}}

{{ dynamic_table_secure_filter('dim_time_tracking_schedules_source', 'us-west') }}
