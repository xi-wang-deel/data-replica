-- subset__us_west__dim_workers.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_people',
    tags = ['ddd', 'ddd_subset'],
    enabled = False
    )
}}


{{ dynamic_table_secure_filter('dim_workers_source', 'us-west', ['ethnicity',
        'pronouns',
        'disability_status',
        'neurodiversity',
        'religious_beliefs',
        'veteran_status',
        'sexual_orientation']
    ) }}
