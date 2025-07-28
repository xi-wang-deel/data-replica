-- int_payroll__eor_gp_contracts

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'marts',
    tags = ['people'],
    )
}}

{%- set payroll_fields = {
    "Base Salary": "base_salary",
    "Gross Pay": "gross_pay",
    "Net Pay": "net_pay",
    "Bonus - Country specific": "bonus_country_specific",
    "Sign-on Bonus": "bonus_signon",
    "Bonus - Other": "bonus_other",
    "Sales Commission/Transaction Bonus": "commissions",
    "Expense Reimbursement (not taxable)": "expenses_reimbursement",
    "Total Wage Additions": "total_wage_additions",
    "Employer Contribution": "employer_contribution",
    "Other Adjustments": "other_adjustments"
} -%}

with fx_rate as (
    select
        date_trunc('MONTH', conversion_month) as conversion_date,
        from_currency,
        to_currency,
        monthly_fx_rate
    from {{ ref('int_forex_monthly') }}
    where from_currency = 'USD'
),

payroll_report_items as (
    select
        g2n_report_id,
        contract_id,
        created_at,
        case
            when funding_amount = 0 then employer_cost
            when employer_cost = 0 then funding_amount
        end as funding_amount
    from {{ ref('gross_to_net_payroll_report_items') }}
),

gross_to_net_payroll_reports as (
    select
        g2n_report_id,
        payroll_event_external_id
    from {{ ref('gross_to_net_payroll_reports') }}
    where g2n_deleted_at is null
),

fact_payroll_cycles as (
    select
        payroll_event_id,
        fx_source_currency,
        fx_destination_currency,
        fx_rate
    from {{ ref('fact_payroll_cycles') }}
),

int_g2n_reports as (
    select
        g2n_report_id,
        g2n_currency_code
    from {{ ref('int_g2n_reports') }}
),

g2n_report_items as (
    select
        contract_id,
        g2n_report_id,
        created_at,
        data
    from {{ ref('stg_deel_public__g2n_report_items') }}
),

employees_hris as (
    select
        contract_id,
        contract_oid,
        contract_type_main
    from {{ ref('dim_deel_employees_hris') }}
),

int_contracts as (
    select
        contract_id,
        compensation_currency
    from {{ ref('int_contracts') }}
),

conversions as (
    select
        ri.contract_id,
        r2.g2n_currency_code,
        date_trunc('MONTH', ri.created_at)::DATE as fx_conversion_date,
        coalesce(pc.fx_source_currency, f.from_currency) as fx_source_currency,
        coalesce(pc.fx_destination_currency, f.to_currency) as fx_destination_currency,
        sum(ri.funding_amount) as funding_amount,
        avg(coalesce(pc.fx_rate, f.monthly_fx_rate)) as fx_rate
    from payroll_report_items as ri
        inner join gross_to_net_payroll_reports as r
            on ri.g2n_report_id = r.g2n_report_id
        inner join fact_payroll_cycles as pc
            on r.payroll_event_external_id = pc.payroll_event_id
        inner join int_g2n_reports as r2
            on r.g2n_report_id = r2.g2n_report_id
        left join fx_rate as f on r2.g2n_currency_code = f.to_currency and date_trunc('MONTH', ri.created_at)::DATE = f.conversion_date::DATE
    group by all
),

workers as (
    select distinct
        e.contract_id,
        e.contract_oid,
        e.contract_type_main,
        c.compensation_currency
    from employees_hris as e
        left join int_contracts as c
            on e.contract_id = c.contract_id
),


payroll as (
    select
        r.contract_id,
        c.contract_oid,
        c.contract_type_main,
        co.g2n_currency_code as compensation_currency,
        date_trunc('MONTH', r.created_at)::DATE as created_date,
        fx_rate as monthly_fx_rate,
        {% for field, alias in payroll_fields.items() %}
            round(sum(coalesce(try_to_double(data['{{ field }}']::text), 0)) / monthly_fx_rate, 2) as {{ alias }}{% if not loop.last %},{% endif %}
        {% endfor %},
        round(sum(try_to_double(data:"Funding Amount"::text)) / monthly_fx_rate, 2) as funding_amount,
        round(sum(try_to_double(data:"Employer Cost"::text)) / monthly_fx_rate, 2) as employer_cost,
        round(sum(co.funding_amount) / monthly_fx_rate, 2) as funding_amount_report_items
    from g2n_report_items as r
        inner join workers as c on r.contract_id = c.contract_id
        left join conversions as co on r.contract_id = co.contract_id and date_trunc('MONTH', r.created_at)::DATE = co.fx_conversion_date
    group by all
),

final as (
    select
        contract_id,
        contract_oid,
        contract_type_main,
        compensation_currency,
        created_date,
        base_salary,
        gross_pay,
        net_pay,
        bonus_country_specific + bonus_signon + bonus_other as bonus,
        commissions,
        expenses_reimbursement,
        total_wage_additions,
        employer_contribution,
        other_adjustments,
        coalesce(funding_amount, employer_cost, funding_amount_report_items) as funding_amount
    from payroll
    where contract_type_main in ('eor', 'gp')
)

select * from final
