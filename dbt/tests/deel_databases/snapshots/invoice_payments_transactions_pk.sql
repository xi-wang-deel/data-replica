{{ config(
    enabled = false
)
}}

select
    invoice_id, 
    payments_transaction_id
from {{ ref('invoice_payments_transactions_snapshot') }}
where dbt_valid_to is null
group by 1, 2
having count(*) > 1