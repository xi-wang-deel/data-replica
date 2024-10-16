-- fact_time_off_approvals.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'time_off',
    tags = ['ddd'],
    secure = True
    )
}}

{{ ddd_secure_view_by_organization('subset__fact_time_off_approvals') }}
