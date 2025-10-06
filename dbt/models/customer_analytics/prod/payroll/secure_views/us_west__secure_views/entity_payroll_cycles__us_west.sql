-- entity_payroll_cycles__us_west.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'payroll_us_west',
    tags = ['ddd'],
    secure = True,
    alias = 'entity_payroll_cyles',
    enabled = False
    )
}}

{{ ddd_secure_view_by_organization('subset__us_west__fact_entity_payroll_cycles',
                                   global_filter = "not (src.experience_type = 'EOR' and src.organization_id != 'a791b0d2-a87a-4e81-89c8-36908f7bd193')") }}
