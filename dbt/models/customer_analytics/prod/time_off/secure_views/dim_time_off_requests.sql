-- dim_time_off_requests.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'time_off',
    tags = ['ddd'],
    secure = True
    )
}}

{{ ddd_secure_view_by_organization('subset__dim_time_off_requests') }}
