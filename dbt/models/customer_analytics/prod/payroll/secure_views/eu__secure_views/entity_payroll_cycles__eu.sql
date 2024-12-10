-- entity_payroll_cycles__eu.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'payroll_eu',
    tags = ['ddd', 'ddd_secure'],
    secure = True,
    alias = 'entity_payroll_cyles'
    )
}}

{{ ddd_secure_view_by_organization('subset__eu__fact_entity_payroll_cycles') }}
