-- fact_worker_contracts_monthly.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'people',
    tags = ['ddd'],
    secure = True
    )
}}

{{ ddd_secure_view_by_organization('subset__fact_worker_contracts_monthly') }}
