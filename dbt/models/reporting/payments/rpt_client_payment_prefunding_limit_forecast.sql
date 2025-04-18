-- rpt_client_payment_prefunding_limit_forecast

{{
  config(
    materialized = 'table',
    unique_key = 'currency_balance_daily_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['daily']
  )
}}

with payroll_predict as (
    select
        active_month,
        organization_id,
        count(distinct iff(contract_type_main = 'eor', contract_id, null)) as count_eor_contracts,
        count(distinct iff(contract_type_main = 'gp', contract_id, null)) as count_gp_contracts,
        count(distinct iff(contract_type_main = 'peo', contract_id, null)) as count_peo_contracts,
        sum(iff(contract_type_main = 'eor', gross_pay_predict_usd, 0)) as sum_eor_gross_pay_next_month_predict_usd,
        sum(iff(contract_type_main = 'gp', gross_pay_predict_usd, 0)) as sum_gp_gross_pay_next_month_predict_usd,
        sum(iff(contract_type_main = 'peo', gross_pay_predict_usd, 0)) as sum_peo_gross_pay_next_month_predict_usd
    from {{ ref('rpt_payroll_forecast') }}
    where organization_id is not null
    group by all
),

ic_predict as (
    select
        date_trunc(month, payment_due_date)::date as payment_due_month,
        organization_id,
        count(distinct contract_id) as count_ic_contracts,
        sum(compensation_rate_usd) as sum_ic_gross_pay_next_month_predict_usd
    from {{ ref('rpt_ic_payouts_forecast') }}
    where organization_id is not null
    group by all
),

prev_month_pay_ins as (
    select
        date_trunc(month, issued_at)::date as issued_month,
        organization_id,
        lead(issued_month) over (partition by organization_id order by issued_month) as next_issued_month,
        sum(amount_usd) as prev_month_pay_in_usd
    from {{ ref('dim_child_invoices') }}
    where status in ('paid', 'processing', 'pending')
        and type not in ('CREDIT_NOTE', 'CREDIT_STATEMENT')
        and issued_month is not null
    group by 1, 2
),

l6m_month_pay_ins as (
    select
        organization_id,
        date_trunc(month, issued_at)::date as issued_month,
        sum(amount_usd) as monthly_pay_in_usd
    from {{ ref('dim_child_invoices') }}
    where status in ('paid', 'processing', 'pending')
        and type not in ('CREDIT_NOTE', 'CREDIT_STATEMENT')
        and issued_month is not null
    group by all
),

max_l6m_month_pay_ins as (
    select
        issued_month,
        organization_id,
        monthly_pay_in_usd,
        max(monthly_pay_in_usd)
            over (partition by organization_id order by issued_month, monthly_pay_in_usd rows between 5 preceding and current row)
            as l6m_max_monthly_pay_in_usd
    from l6m_month_pay_ins
    group by 1, 2, 3
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key([
            'coalesce(p.active_month, ic.payment_due_month)',
            'coalesce(p.organization_id, ic.organization_id)'
        ]) }} as unique_key,
        coalesce(p.active_month, ic.payment_due_month)::date as forecasted_month,
        coalesce(p.organization_id, ic.organization_id) as org_id,
        o.name as company_name,
        'https://admin.deel.network/organizations/' || coalesce(p.organization_id, ic.organization_id) || '/overview' as admin_dash_link,
        coalesce(ic.count_ic_contracts, 0) as count_payable_ic_contracts,
        coalesce(p.count_eor_contracts, 0) as count_payable_eor_contracts,
        coalesce(p.count_gp_contracts, 0) as count_payable_gp_contracts,
        coalesce(p.count_peo_contracts, 0) as count_payable_peo_contracts,
        coalesce(ic.sum_ic_gross_pay_next_month_predict_usd, 0) as sum_ic_gross_pay_next_month_predict_usd,
        coalesce(p.sum_eor_gross_pay_next_month_predict_usd, 0) as sum_eor_gross_pay_next_month_predict_usd,
        coalesce(p.sum_gp_gross_pay_next_month_predict_usd, 0) as sum_gp_gross_pay_next_month_predict_usd,
        coalesce(p.sum_peo_gross_pay_next_month_predict_usd, 0) as sum_peo_gross_pay_next_month_predict_usd,
        coalesce(ic.sum_ic_gross_pay_next_month_predict_usd, 0)
        + coalesce(p.sum_eor_gross_pay_next_month_predict_usd, 0)
        + coalesce(p.sum_gp_gross_pay_next_month_predict_usd, 0)
        + coalesce(p.sum_peo_gross_pay_next_month_predict_usd, 0) as sum_gross_pay_next_month_predict_usd,
        coalesce(pm.prev_month_pay_in_usd, 0) as last_month_pay_in_usd,
        coalesce(max_l6m.l6m_max_monthly_pay_in_usd, 0) as l6m_max_monthly_pay_in_usd,
        div0(sum_gross_pay_next_month_predict_usd - l6m_max_monthly_pay_in_usd, l6m_max_monthly_pay_in_usd) as diff_pct

    from payroll_predict as p
        full outer join ic_predict as ic
            on
                p.organization_id = ic.organization_id
                and p.active_month = ic.payment_due_month
        left join {{ ref('dim_organization') }} as o
            on org_id = o.organization_id
        left join prev_month_pay_ins as pm
            on
                org_id = pm.organization_id
                and dateadd(month, -1, forecasted_month) = pm.issued_month
        left join max_l6m_month_pay_ins as max_l6m
            on
                org_id = max_l6m.organization_id
                and dateadd(month, -1, forecasted_month) = max_l6m.issued_month
    where forecasted_month <= add_months(date_trunc(month, current_date), 3)
    group by all
)

select *
from final
