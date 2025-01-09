-- ic_forecast_model_input_due_payment_agg_payment_method_and_currency

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    enabled = false,
    schema = 'treasury',
    tags = ['hourly']
  )
}}

with date_range as (
    select date as generated_date
    from {{ ref('dim_date') }}
    where date between dateadd('year', -1, current_date()) and dateadd('year', 1, current_date())
),

load_due_payments as (
    select
        contract_id,
        payment_cycle_scale,
        previous_payout_custom_payment_method_and_currency,
        contract_type_group,
        estimated_paid_work_last_month_payment_method_and_currency_amount_usd,
        payment_due_at,
        payment_due_date

    from {{ ref('ic_forecast_model_input_due_payment') }}
),

due_payments_per_day as (
    select
        dr.generated_date as due_payment_reference_date,
        dp.payment_cycle_scale,
        dp.previous_payout_custom_payment_method_and_currency,
        dp.contract_type_group,
        count(
            distinct case
                when dp.payment_due_at between dateadd(day, 1, dr.generated_date) and dateadd(day, 2, dr.generated_date) then dp.contract_id
            end
        ) as count_contract_due_next_day,
        avg(
            case
                when
                    dp.payment_due_at between dateadd(day, 1, dr.generated_date) and dateadd(day, 2, dr.generated_date)
                    then dp.estimated_paid_work_last_month_payment_method_and_currency_amount_usd
            end
        )::number(10, 2) as avg_payment_due_next_day

    from date_range as dr
        left join load_due_payments as dp on dp.payment_due_date between dr.generated_date and dateadd(day, 14, dr.generated_date)
    where
        dp.previous_payout_custom_payment_method_and_currency is not null
        and dp.contract_type_group is not null
    group by all
),

final as (
    select
        -- IDs

        -- Strings
        {{ dbt_utils.generate_surrogate_key(['payment_cycle_scale', 'contract_type_group',
            'previous_payout_custom_payment_method_and_currency', 'due_payment_reference_date']) }} as unique_key,
        payment_cycle_scale,
        contract_type_group,
        previous_payout_custom_payment_method_and_currency,

        -- Numerics
        count_contract_due_next_day,
        avg_payment_due_next_day,

        -- Booleans

        -- Dates
        due_payment_reference_date

        -- Timestamps

        -- Semi-structured data

    from due_payments_per_day
)

select *
from final
