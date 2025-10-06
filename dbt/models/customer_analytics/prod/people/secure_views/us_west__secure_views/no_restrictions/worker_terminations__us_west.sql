-- worker_terminations__us_west.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'people_us_west',
    tags = ['ddd'],
    secure = True,
    alias = 'worker_terminations',
    enabled = False
    )
}}

{{ ddd_secure_view_by_organization('subset__us_west__dim_worker_terminations',
                                   filter_eor_columns = ['termination_impact_id', 'termination_reason', 'termination_initiated_by',
                                                         'termination_description', 'deposit_refund_amount', 'is_eligible_for_rehire',
                                                         'termination_updated_at']) }}
