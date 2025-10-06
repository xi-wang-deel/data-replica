-- ic_forecast_model_input_synthetic_due_payment

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly']
  )
}}


with synthetic_records as (
    select
        1 as idx_generated_records,
        false as is_synthetic,
        contract_id,
        payment_cycle_id,
        payment_cycle_scale,
        cycle_end_type,
        first_cycle_day,
        second_cycle_day,
        payment_due_days,
        status,
        is_pay_before_weekends,
        start_at,
        end_at

    from {{ ref('ic_forecast_model_input_payment_cycle_enriched') }}
    where is_synthetic = false
    union all
    select
        idx_generated_records + 1 as idx_generated_records,
        true as is_synthetic,
        contract_id,
        payment_cycle_id,
        payment_cycle_scale,
        cycle_end_type,
        first_cycle_day,
        second_cycle_day,
        payment_due_days,
        status,
        is_pay_before_weekends,
        dateadd('microsecond', 1, end_at) as start_at,
        case
            when payment_cycle_scale = 'weekly' then dateadd('week', 1, end_at)
            when payment_cycle_scale = 'biweekly' then dateadd('week', 2, end_at)
            when payment_cycle_scale = 'monthly' and first_cycle_day < 30 then dateadd('month', 1, end_at)
            when
                payment_cycle_scale = 'monthly' and last_day(end_at) = date_trunc('day', end_at)
                then dateadd('day', -1, dateadd('month', 1, dateadd('day', 1, end_at)))
            when payment_cycle_scale = 'monthly' then dateadd('month', 1, end_at)
            when payment_cycle_scale = 'semimonthly' then dateadd('month', 1, start_at)
        end as end_at

    from synthetic_records
    where idx_generated_records < 30
),

synthetic_due_payment as (
    select
        *,
        case
            when
                is_pay_before_weekends = true and dayofweek(dateadd('day', payment_due_days, end_at)) = 0
                then dateadd('day', payment_due_days - 2, end_at)
            else dateadd('day', payment_due_days, end_at)
        end as due_at

    from synthetic_records
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['payment_cycle_id', 'idx_generated_records']) }} as unique_key,
        contract_id,

        -- Strings

        -- Numerics

        -- Booleans
        is_synthetic,

        -- Dates

        -- Timestamps
        due_at,
        start_at,
        end_at

        -- Semi-structured data

    from synthetic_due_payment
)

select * from final
