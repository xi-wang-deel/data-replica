-- worker_employment_terms__eu.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'people_eu',
    tags = ['ddd'],
    secure = True,
    alias = 'worker_employment_terms',
    enabled = False
    )
}}

{{ ddd_secure_view_by_organization('subset__eu__dim_worker_employment_terms',
                                   filter_eor_columns = ['is_hourly_compensation', 'compensation_scale', 'compensation_rate', 'annualized_compensation_estimated']) }}
