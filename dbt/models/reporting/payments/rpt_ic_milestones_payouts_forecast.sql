-- rpt_ic_milestones_payouts_forecast

{{ config(
    materialized = 'table',
    unique_key = 'ic_milestones_activity_forecast_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
) }}

with contract_paid_invoices_history as (
    select
        ci.contract_id,
        ci.organization_id,
        ci.invoice_id,
        ci.paid_at,
        ci.amount_usd
    from {{ ref('dim_child_invoices') }} as ci
    where
        ci.contract_type in ('payg_milestones', 'pay_as_you_go_time_based', 'payg_tasks')
        and ci.status = 'paid'
        and date_trunc(month, ci.paid_at)::date <= date_trunc(month, current_date)
),

monthly_milestones_contracts_paid_statistics as (
    select
        date_trunc(month, paid_at)::date as paid_month,
        contract_id,
        sum(amount_usd) as total_sum_amount_usd,
        -- L3M average calculation: current month and 2 preceding months
        avg(sum(amount_usd))
            over (partition by contract_id order by date_trunc(month, paid_at)::date asc rows between 3 preceding and current row)
            as l3m_avg_sum_amount_usd
    from contract_paid_invoices_history
    group by 1, 2
),

months_spine as (
    select date_trunc(month, date)::date as month
    from {{ ref('dim_date') }}
    where date >= '2023-09-01' and date < dateadd(day, 180, date_trunc(month, current_date()))
    group by 1 -- Equivalent to grouping by the SELECTed column
),

contracts_compensation as (
    select
        contract_id,
        compensation_rate_usd
    from {{ ref('int_contracts') }}
),

montly_contract_activity as (
    -- This CTE defines monthly attributes for active PAYG milestone contracts
    select
        ca.contract_id,
        ca.organization_id,
        date_trunc(month, ca.date)::date as activity_month,
        ca.first_work_date::date as first_work_date, -- Assuming this is needed for tenure calculation
        -- Tenure calculation based on first_work_date and the activity_month
        max(datediff(month, ca.first_work_date::date, date_trunc(month, ca.date)::date))
            over (partition by ca.contract_id)
            as max_count_contract_tenure_months,
        max(ca.end_date)::date as contract_end_date,
        max(ca.created_at)::date as created_date
    from {{ ref('fact_contracts_activity') }} as ca
        left join contracts_compensation as cc
            on ca.contract_id = cc.contract_id
    where
        ca.contract_type in ('payg_milestones', 'pay_as_you_go_time_based', 'payg_tasks')
        and coalesce(cc.compensation_rate_usd, 0) = 0 -- Taking contracts w/o compensation data to avoid duplication w/ IC forecast
        and ca.is_active_on_date -- Assuming this is a boolean flag in your source
        and ca.worker_signed_at is not null
        and ca.client_signed_at is not null
        and ca.first_payment_date is not null
    group by 1, 2, 3, 4
),

monthly_forecast as (
    select distinct -- Important: keeps one row if joins produce duplicates with identical selected fields
        ms.month as analysed_month,
        ca.contract_id,
        ca.organization_id,
        ca.contract_end_date,
        ca.max_count_contract_tenure_months, -- Added to be available for QUALIFY clause
        ps.total_sum_amount_usd, -- This will be from ps.paid_month which is (analysed_month + 1 month)
        last_value(ps.l3m_avg_sum_amount_usd ignore nulls)
            over (partition by ca.contract_id order by ms.month asc rows between unbounded preceding and current row)
            as l3m_avg_sum_amount_usd,
        last_value(ps.paid_month ignore nulls)
            over (partition by ca.contract_id order by ms.month asc rows between unbounded preceding and current row)
            as last_paid_month,
        datediff(
            month,
            last_value(ps.paid_month ignore nulls)
                over (partition by ca.contract_id order by ms.month asc rows between unbounded preceding and current row),
            ms.month
        ) as count_months_since_last_payment
    from months_spine as ms
        left join montly_contract_activity as ca
        -- Conditional join logic based on whether ms.month is past/current or future
            on iff(
                ms.month <= date_trunc(month, current_date),
                ms.month = ca.activity_month and ca.contract_id is not null, -- Ensure contract_id is not null for past/current joins
                (ca.contract_end_date is null or ms.month <= ca.contract_end_date) and ca.contract_id is not null -- Ensure contract_id for future joins
            )
        left join monthly_milestones_contracts_paid_statistics as ps
            on
                ca.contract_id = ps.contract_id
                and ms.month = dateadd(month, -1, ps.paid_month) -- This means ps.paid_month = analysed_month + 1 month
    qualify (
        (ps.total_sum_amount_usd > 0 or count_months_since_last_payment <= 3)
        or ca.max_count_contract_tenure_months <= 1 -- Include new contracts (tenure <=1 month)
    )
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['analysed_month', 'organization_id']) }} as ic_milestones_forecast_id,
        analysed_month,
        organization_id,
        count(distinct contract_id) as count_ic_milestones_contracts,
        sum(l3m_avg_sum_amount_usd) as sum_ic_milestones_gross_pay_predict_usd,
        sum(coalesce(total_sum_amount_usd, 0)) as sum_ic_milestones_gross_pay_actual_usd
    from monthly_forecast
    where l3m_avg_sum_amount_usd > 0 -- Final filter based on predicted amount
    group by 1, 2, 3
)

select *
from final
