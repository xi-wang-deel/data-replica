-- subset__us_west__fact_worker_contracts_monthly__no_comp_info.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_people',
    tags = ['ddd', 'ddd_subset'],
    enabled = False
    )
}}


{{ dynamic_table_secure_filter('fact_worker_contracts_monthly_source', 'us-west') }}
