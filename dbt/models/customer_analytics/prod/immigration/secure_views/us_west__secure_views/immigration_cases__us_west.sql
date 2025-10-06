-- immigration_cases__us_west.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'immigration_us_west',
    tags = ['ddd'],
    secure = True,
    alias = 'equity',
    enabled = False
    )
}}

{{ ddd_secure_view_by_organization('subset__us_west__dim_immigration_cases') }}
