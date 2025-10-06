-- subset__us_west__dim_worker_employment_terms__no_comp_info.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_people',
    tags = ['ddd', 'ddd_subset'],
    enabled = False
    )
}}


{{ dynamic_table_secure_filter('dim_worker_employment_terms_source', 'us-west',
        ['annualized_compensation_estimated', 'compensation_rate']
    )
}}
