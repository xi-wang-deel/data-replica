-- time_tracking_shifts__us_west.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'time_tracking_us_west',
    tags = ['ddd'],
    secure = True,
    alias = 'time_tracking_shifts',
    enabled = False
    )
}}

{{ ddd_secure_view_by_organization('subset__us_west__dim_time_tracking_shifts',
                                   filter_eor_columns = ['employee_type']) }}
