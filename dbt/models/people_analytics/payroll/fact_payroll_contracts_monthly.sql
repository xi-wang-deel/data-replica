-- fact_payroll_contracts_monthly

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'marts',
    tags = ['people'],
    )
}}

with workers as (
    select distinct
        worker_id,
        contract_id,
        contract_oid,
        contract_type_main,
        contract_country,
        base_month,
        was_active_first_day_of_month,
        termination_end_date
    from {{ ref('fact_workers_daily_activity') }}
    qualify row_number() over (partition by contract_id, base_month order by base_date desc) = 1
),

hris_monthly_payroll as (
    select
        'Workers Activity' as source,
        contract_id,
        base_month,
        contract_type_main,
        ote_usd as base_salary,
        round(on_target_bonus_monthly_usd, 2) as bonus,
        round(on_target_commission_monthly_usd, 2) as commissions,
        0 as expenses_reimbursement,
        round((ote_usd * flc_multiplier) - ote_usd, 2) as total_wage_additions,
        monthly_benefits_plan_cost_usd as employer_contribution,
        0 as other_adjustments,
        worker_cost_usd_estimated as funding_amount
    from {{ ref('fact_workers_daily_activity') }}
    qualify row_number() over (partition by contract_id, base_month order by base_date desc) = 1
),

ic_monthly_payroll as (
    select
        'Invoices' as source,
        contract_id,
        created_date as base_month,
        contract_type_main,
        base_salary,
        bonus,
        commission as commissions,
        expenses_reimbursement,
        total_wage_additions,
        0 as employer_contribution,
        0 as other_adjustments,
        funding_amount
    from {{ ref('int_payroll__ic_contracts') }}
),

eor_gp_monthly_payroll as (
    select
        'G2N' as source,
        contract_id,
        created_date as base_month,
        contract_type_main,
        base_salary,
        bonus,
        commissions,
        expenses_reimbursement,
        total_wage_additions,
        employer_contribution,
        other_adjustments,
        funding_amount
    from {{ ref('int_payroll__eor_gp_contracts') }}
),

unpaid_leave_periods as (
    select
        recipient_worker_id as worker_id,
        date_trunc(month, pto_start_date) as start_date_month,
        max(date_trunc(month, pto_end_date)) as end_date_month
    from {{ ref('im_time_off') }}
    where time_off_type ilike '%unpaid leave%'
    group by all
),

unpaid_leave_months_expanded as (
    select
        start_date_month as expanded_month,
        end_date_month,
        start_date_month,
        worker_id
    from unpaid_leave_periods

    union all

    select
        dateadd(month, 1, expanded_month),
        end_date_month,
        start_date_month,
        worker_id
    from unpaid_leave_months_expanded
    where expanded_month < end_date_month
),

unpaid_leave_months as (
    select distinct
        worker_id,
        expanded_month as base_month,
        true as is_unpaid_leave,
    from unpaid_leave_months_expanded
),

all_monthly_payroll as (
    select * from hris_monthly_payroll where contract_type_main = 'hris'
    union all
    select * from ic_monthly_payroll
    union all
    select * from eor_gp_monthly_payroll
),

final as (
    select
        w.base_month,
        w.worker_id,
        w.contract_id,
        w.contract_oid,
        w.contract_type_main,
        t.is_unpaid_leave,
        not(c.source is null and t.is_unpaid_leave is null) as is_payroll_found,
        w.termination_end_date,
        c.source,
        w.contract_country,
        c.base_salary,
        c.bonus,
        c.commissions,
        c.expenses_reimbursement,
        c.total_wage_additions,
        c.employer_contribution,
        c.other_adjustments,
        c.funding_amount,
        h.funding_amount as worker_cost_usd_estimated,
        div0null(c.funding_amount, worker_cost_usd_estimated) as cost_difference_multiplier
    from workers as w
        left join all_monthly_payroll as c
            on w.contract_id = c.contract_id and w.base_month = c.base_month
        left join hris_monthly_payroll as h
            on w.contract_id = h.contract_id and w.base_month = h.base_month
        left join unpaid_leave_months as t on w.worker_id = t.worker_id and w.base_month = t.base_month
    where
        w.base_month >= '2025-01-01'
        and w.base_month < date_trunc(month, current_date())
        and was_active_first_day_of_month = true
        and (
            w.base_month != date_trunc(month, termination_end_date)
            or termination_end_date is null
        )
        and w.contract_type_main != 'cmod'
)

select * from final
