-- int_netsuite_legalpad_sales_marketing_expenses.sql

{{
  config(
    materialized = 'view',
    schema = 'sales_legalpad',
    unique_key = '',
    tags = ['legalpad']
  )
}}

select
    *
from
    {{ ref("ns_transactions")}}
where
    subsidiary_name = 'Legalpad Inc'
    and department_name in ('Sales', 'Marketing')
    and account_type_name = 'Expense'