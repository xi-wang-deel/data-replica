-- worker_terminations__eu.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'people_eu',
    tags = ['ddd', 'ddd_secure'],
    secure = True,
    alias = 'worker_terminations'
    )
}}

{{ ddd_secure_view_by_organization('subset__eu__dim_worker_terminations') }}
