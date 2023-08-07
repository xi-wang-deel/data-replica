-- fact_pro_rata_payments.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['payments', 'hourly', 'transform']
) }}

with final as (
    select
        payment_id,
        profile_id,
        calculation_type,
        type,
        filename,
        custom_amount,
        cycle_work_days,
        remaining_days,
        daily_rate,
        total,
        work_week_start,
        work_week_end,
        original_cycle_start,
        cycle_start,
        cycle_end,
        created_at,
        updated_at
    from {{ ref('stg_deel_public__pro_rata_payments') }}
)

select *
from final
