-- legal_entities__us_west.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'people_us_west',
    tags = ['ddd', 'ddd_secure'],
    secure = True,
    alias = 'legal_entities'
    )
}}

{{ ddd_secure_view_by_organization('subset__us_west__dim_customer_legal_entities') }}
