{{ config(
    enabled = false
) }}

select
    invoice_id, 
    payment_cycle_id
from {{ ref('invoices_payment_cycles_snapshot') }}
where dbt_valid_to is null
group by 1, 2
having count(*) > 1
