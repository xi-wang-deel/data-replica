-- timeoff_requests__eu.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'time_off_eu',
    tags = ['ddd'],
    secure = True,
    alias = 'timeoff_requests',
    enabled = False
    )
}}

{{ ddd_secure_view_by_organization('subset__eu__dim_time_off_requests') }}
