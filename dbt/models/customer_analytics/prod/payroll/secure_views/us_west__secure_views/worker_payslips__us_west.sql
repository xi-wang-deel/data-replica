-- worker_payslips__us_west.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'payroll_us_west',
    tags = ['ddd'],
    secure = True,
    alias = 'worker_payslips',
    enabled = False
    )
}}

{{ ddd_secure_view_by_organization('subset__us_west__fact_worker_payslips',
                                   filter_eor_columns = ['is_hourly_compensation', 'compensation_scale', 'compensation_rate', 'annualized_compensation_estimated'],
                                   global_filter = "not (src.contract_category = 'eor' and src.organization_id != 'a791b0d2-a87a-4e81-89c8-36908f7bd193')") }}
