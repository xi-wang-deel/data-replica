-- int_netsuite_legalpad_sales_marketing_expenses.sql

{{
  config(
    materialized = 'view',
    schema = 'sales_legalpad',
    unique_key = '',
    tags = ['legalpad'],
    enabled = false
  )
}}

with lp_sm_expense_transformation as (
    select
        date_trunc('month', accounting_period_ending) as accounting_period,
        case
            when department_name = 'Marketing' and account_name in ('Paid Conferences/Events')
                then 'Event / Webinar'
            when department_name = 'Marketing' and account_name in ('Paid Partner Marketing')
                then 'Partner'
            when department_name = 'Marketing' and account_name in ('Paid Advertising')
                then 'Paid Media'
            else 'General'
        end as channel_category,
        round(sum(transaction_amount),2) as total_expenses
    from
        {{ ref("ns_transactions") }}
    where
        subsidiary_name = 'Legalpad Inc'
        and department_name in ('Sales', 'Marketing')
        and account_type_name = 'Expense'
        and account_name in (
                            'Payroll taxes',
                            'Salary',
                            'Sales commissions payment',
                            'Cloud Costs',
                            'Paid Partner Marketing',
                            'Paid Advertising',
                            'Paid Conferences/Events',
                            'Inbound - Core Marketing Tools/Services')
        and accounting_period > '2022-07-01' -- this is date when Legalpad expenses start in Deel Netsuite
    group by accounting_period, channel_category
)

select *
from lp_sm_expense_transformation
