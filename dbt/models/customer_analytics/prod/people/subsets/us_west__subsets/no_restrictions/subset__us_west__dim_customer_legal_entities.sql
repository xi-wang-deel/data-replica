-- subset__us_west__dim_customer_legal_entities.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_people',
    tags = ['ddd', 'ddd_subset'],
    enabled = False
    )
}}


{{ dynamic_table_secure_filter('dim_customer_legal_entities_source', 'us-west') }}
