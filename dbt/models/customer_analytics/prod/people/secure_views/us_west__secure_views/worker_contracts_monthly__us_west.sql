-- worker_contracts_monthly__us_west.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'people_us_west',
    tags = ['ddd', 'ddd_secure'],
    secure = True,
    alias = 'worker_contracts_monthly'
    )
}}

{{ ddd_secure_view_by_organization('subset__us_west__fact_worker_contracts_monthly') }}
