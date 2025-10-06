-- subset__us_west__dim_workers__no_comp_info.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_people',
    tags = ['ddd', 'ddd_subset'],
    enabled = False
    )
}}


{{ dynamic_table_secure_filter('dim_workers_source', 'us-west',
    ['annualized_compensation_estimated', 'compensation_rate', 'ethnicity',
        'pronouns',
        'disability_status',
        'neurodiversity',
        'religious_beliefs',
        'veteran_status',
        'sexual_orientation']
    )
}}
