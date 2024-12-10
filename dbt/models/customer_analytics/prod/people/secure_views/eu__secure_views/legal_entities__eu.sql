-- legal_entities__eu.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'people_eu',
    tags = ['ddd', 'ddd_secure'],
    secure = True,
    alias = 'legal_entities'
    )
}}

{{ ddd_secure_view_by_organization('subset__eu__dim_customer_legal_entities') }}
