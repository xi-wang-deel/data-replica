-- worker_contracts__us_west__no_comp_info.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'people_us_west',
    tags = ['ddd'],
    secure = True,
    alias = 'worker_contracts_no_comp',
    enabled = False
    )
}}

{{ ddd_secure_view_by_organization('subset__us_west__dim_worker_contracts__no_comp_info') }}
