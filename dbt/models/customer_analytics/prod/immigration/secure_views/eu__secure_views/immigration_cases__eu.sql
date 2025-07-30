-- immigration_cases__eu.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'immigration__eu',
    tags = ['ddd'],
    secure = True,
    alias = 'equity',
    enabled = False
    )
}}

{{ ddd_secure_view_by_organization('subset__eu__dim_immigration_cases') }}
