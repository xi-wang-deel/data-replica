-- rpt_ic_payouts_forecast

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
) }}

with load_payment_cycle as (
    select
        contract_id,
        start_at,
        end_at,
        due_at,
        payment_cycle_id,
        date_trunc('day', due_at) as payment_due_date
    from {{ ref('stg_deel_public__payment_cycle') }}
    where start_at >= dateadd(month, -18, current_date())
),

due_payment_with_synthetic_date as (
    select
        due_at,
        start_at,
        date_trunc('day', due_at) as payment_due_date,
        end_at,
        contract_id,
        false as is_due_payment_synthetic,
        payment_cycle_id::string as payment_cycle_id
    from load_payment_cycle

    union all

    select
        due_at,
        start_at,
        date_trunc('day', due_at) as payment_due_date,
        end_at,
        contract_id,
        true as is_due_payment_synthetic,
        unique_key as payment_cycle_id
    from {{ ref('ic_forecast_model_input_synthetic_due_payment') }}
    where is_synthetic = true
),

ic_contracts as (
    select
        c.contract_id,
        c.organization_id,
        c.contract_oid,
        c.activated_at::date as start_date,
        c.deactivated_at::date as end_date,
        c.last_payment_at,
        c.status,
        c.contract_country as country,
        c.admin_dash_link,
        c.contract_type_main,
        c.compensation_rate_usd,
        c.compensation_scale,
        c.payment_cycle_scale,
        c.contract_type
    from {{ ref('int_contracts') }} as c
    where
        c.contract_type_main in ('ic')
        and c.activated_at is not null
        and ((c.start_date <= c.end_date) or c.end_date is null)
        and c.compensation_rate_usd > 0
        -- This filter excludes dormant contract using check if contract was paid in the last 90 day,
        -- or contract start date for contract_type = pay_as_you_go_time_based, payg_tasks is on or after forecasted month
        -- OR for contract_type = ongoing_time_based we expect them to always be paid even if start is before forecasted month and it was never paid (exception for migration of contracts from other vendors to Deel)
        and (
            c.last_payment_at::date >= dateadd(day, -90, current_date)
            or (date_trunc(month, start_date) >= date_trunc(month, current_date) or c.contract_type = 'ongoing_time_based')
        )
),

cycles_and_ic_contracts as (
    select
        ic.admin_dash_link,
        ic.organization_id,
        c.payment_cycle_id,
        c.contract_id,
        ic.contract_type,
        ic.payment_cycle_scale,
        c.payment_due_date,
        c.start_at::date as cycle_start_date,
        ic.compensation_scale,
        ic.compensation_rate_usd
    from due_payment_with_synthetic_date as c
        inner join ic_contracts as ic
            on c.contract_id = ic.contract_id
    where true
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['contract_id', 'payment_cycle_id']) }} as unique_key,
        contract_id,
        organization_id,
        payment_cycle_id,
        admin_dash_link,
        contract_type,
        payment_cycle_scale,
        payment_due_date,
        cycle_start_date,
        compensation_scale,
        case
            when compensation_scale = 'hourly' then compensation_rate_usd * 8
            when compensation_scale = 'daily' then compensation_rate_usd
            when compensation_scale = 'weekly' then compensation_rate_usd / 5
            when compensation_scale = 'biweekly' then compensation_rate_usd / 10
            when compensation_scale = 'semimonthly' then compensation_rate_usd / 11
            when compensation_scale = 'monthly' then compensation_rate_usd / 21
            when compensation_scale = 'quarterly' then compensation_rate_usd / 63
            when compensation_scale = 'annually' then compensation_rate_usd / 253
        end as daily_compensation_rate_usd,
        case
            when compensation_scale != payment_cycle_scale and compensation_scale != 'custom'
                then
                    case
                        when payment_cycle_scale in ('monthly', 'calendar-month') then daily_compensation_rate_usd * 21
                        when payment_cycle_scale = 'semimonthly' then daily_compensation_rate_usd * 11
                        when payment_cycle_scale = 'weekly' then daily_compensation_rate_usd * 5
                        when payment_cycle_scale = 'biweekly' then daily_compensation_rate_usd * 10
                    end
            else compensation_rate_usd
        end as compensation_rate_usd
    from cycles_and_ic_contracts
    group by all
)

select *
from final
