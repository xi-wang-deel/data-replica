-- int_payroll__ic_contracts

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
        contract_id,
        contract_oid,
        contract_type_main
    from {{ ref('dim_deel_employees_hris') }}
),

fact_hourly_report as (
    select
        invoice_id,
        contract_id,
        type,
        status,
        total_usd
    from {{ ref('fact_hourly_report') }}
),

int_child_invoices as (
    select
        invoice_id,
        paid_at
    from {{ ref('int_child_invoices') }}
),

invoices as (
    select
        f.contract_id,
        sum(f.total_usd) as total_usd,
        date_trunc('MONTH', c.paid_at)::DATE as created_date,
        case
            when f.type in ('work', 'pro_rata') then 'base_salary'
            when f.type in ('bonus', 'milestone') then 'bonus'
            when f.type = 'commission' then 'commission'
            when f.type in ('expense', 'refund') then 'expenses_reimbursement'
            when f.type in ('vat', 'overtime') then 'total_wage_additions'
            when f.type in ('deduction', 'offcycle', 'other') then 'other_adjustments'
            else 'not_found'
        end as category
    from fact_hourly_report as f
        inner join int_child_invoices as c
            on f.invoice_id = c.invoice_id
    where f.status in ('paid')
    group by all
),

pivoted_invoices as (
    select
        contract_id,
        created_date,
        round(coalesce(base_salary, 0), 2) as base_salary,
        round(coalesce(bonus, 0), 2) as bonus,
        round(coalesce(commission, 0), 2) as commission,
        round(coalesce(expenses_reimbursement, 0), 2) as expenses_reimbursement,
        round(coalesce(total_wage_additions, 0), 2) as total_wage_additions,
        round(coalesce(other_adjustments, 0), 2) as other_adjustments,
        round(coalesce(not_found, 0), 2) as not_found
    from invoices
        pivot (
            sum(total_usd) for category in (
                'base_salary',
                'bonus',
                'commission',
                'expenses_reimbursement',
                'total_wage_additions',
                'other_adjustments',
                'not_found'
            )
        )
            as p (
                contract_id,
                created_date,
                base_salary,
                bonus,
                commission,
                expenses_reimbursement,
                total_wage_additions,
                other_adjustments,
                not_found
            )
),

final as (
    select
        p.contract_id,
        w.contract_oid,
        w.contract_type_main,
        created_date,
        base_salary,
        bonus,
        commission,
        expenses_reimbursement,
        total_wage_additions,
        other_adjustments,
        not_found,
        base_salary
        + bonus
        + commission
        + expenses_reimbursement
        + total_wage_additions
        + other_adjustments
        + not_found as funding_amount
    from pivoted_invoices as p
        inner join workers as w on p.contract_id = w.contract_id
    where w.contract_type_main = 'ic' and created_date >= '2024-01-01'
    order by p.contract_id asc, created_date asc
)

select * from final
