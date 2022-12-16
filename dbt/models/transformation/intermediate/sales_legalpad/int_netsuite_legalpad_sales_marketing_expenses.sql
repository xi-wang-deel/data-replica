-- int_netsuite_legalpad_sales_marketing_expenses.sql

{{
  config(
    materialized = 'view',
    schema = 'sales_legalpad',
    unique_key = '',
    tags = ['legalpad']
  )
}}

with lp_sm_expense_transformation as (
    select
        date_trunc('month', accounting_period_ending) as accounting_period,
        --department_name,
        case
            /*when DEPARTMENT_NAME = 'Marketing' and ACCOUNT_NAME in ('Salary', 'Payroll taxes', 'Cloud Costs', 'Inbound - Core Marketing Tools/Services')
                then 'General'*/
            when DEPARTMENT_NAME = 'Marketing' and ACCOUNT_NAME in ('Paid Conferences/Events')
                then 'Event / Webinar'
            when DEPARTMENT_NAME = 'Marketing' and ACCOUNT_NAME in ('Paid Partner Marketing')
                then 'Partner'
            when DEPARTMENT_NAME = 'Marketing' and ACCOUNT_NAME in ('Paid Advertising')
                then 'Paid Media'
            else 'General'
        end as channel_category,
        ROUND(SUM(TRANSACTION_AMOUNT),2) as total_expenses
    from
        {{ ref("ns_transactions") }}
    where
        subsidiary_name = 'Legalpad Inc'
        and department_name in ('Sales', 'Marketing')
        and account_type_name = 'Expense'
        and account_name IN (
                            'Payroll taxes',
                            'Salary',
                            'Sales commissions payment',
                            'Cloud Costs',
                            'Paid Partner Marketing',
                            'Paid Advertising',
                            'Paid Conferences/Events',
                            'Inbound - Core Marketing Tools/Services')
        and accounting_period > '2022-07-01'
    group by accounting_period, channel_category
)

select *
from lp_sm_expense_transformation