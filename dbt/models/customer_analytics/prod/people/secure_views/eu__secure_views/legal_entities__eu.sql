-- legal_entities__eu.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'people_eu',
    tags = ['ddd'],
    secure = True,
    alias = 'legal_entities',
    enabled = False
    )
}}

{{ ddd_secure_view_by_organization('subset__eu__dim_customer_legal_entities') }}
