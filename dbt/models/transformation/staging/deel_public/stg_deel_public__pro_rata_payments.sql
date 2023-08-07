-- stg_deel_public__pro_rata_payments.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as payment_id,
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
    from {{ source('deel_public', 'pro_rata_payments') }}
    where
        _fivetran_deleted = false
)

select *
from final
