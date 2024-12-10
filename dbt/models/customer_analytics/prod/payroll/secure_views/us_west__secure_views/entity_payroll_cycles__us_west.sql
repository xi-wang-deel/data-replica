-- entity_payroll_cycles__us_west.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'payroll_us_west',
    tags = ['ddd', 'ddd_secure'],
    secure = True,
    alias = 'entity_payroll_cyles'
    )
}}

{{ ddd_secure_view_by_organization('subset__us_west__fact_entity_payroll_cycles') }}
