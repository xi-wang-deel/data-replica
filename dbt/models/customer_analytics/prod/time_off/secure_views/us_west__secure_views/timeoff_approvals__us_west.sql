-- timeoff_approvals__us_west.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'time_off_us_west',
    tags = ['ddd'],
    secure = True,
    alias = 'timeoff_approvals',
    enabled = False
    )
}}

{{ ddd_secure_view_by_organization('subset__us_west__fact_time_off_approvals') }}
