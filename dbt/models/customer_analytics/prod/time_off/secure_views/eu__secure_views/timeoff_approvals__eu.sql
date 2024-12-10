-- timeoff_approvals__eu.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'time_off_eu',
    tags = ['ddd', 'ddd_secure'],
    secure = True,
    alias = 'timeoff_approvals'
    )
}}

{{ ddd_secure_view_by_organization('subset__eu__fact_time_off_approvals') }}
