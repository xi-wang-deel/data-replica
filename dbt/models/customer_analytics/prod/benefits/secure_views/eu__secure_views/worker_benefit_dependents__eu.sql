-- worker_benefit_dependents__eu.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'benefits_eu',
    tags = ['ddd'],
    secure = True,
    alias = 'worker_benefit_dependents',
    enabled = False
    )
}}

{{ ddd_secure_view_by_organization('subset__eu__fact_worker_benefit_dependents',
                                   filter_eor_columns = ['is_hourly_compensation', 'compensation_scale', 'compensation_rate', 'annualized_compensation_estimated']) }}
