-- worker_contracts__eu.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'people_eu',
    tags = ['ddd'],
    secure = True,
    alias = 'worker_contracts',
    enabled = False
    )
}}

{{ ddd_secure_view_by_organization('subset__eu__dim_worker_contracts',
                                   filter_eor_columns = ['is_hourly_compensation', 'compensation_scale', 'compensation_rate', 'annualized_compensation_estimated']) }}
