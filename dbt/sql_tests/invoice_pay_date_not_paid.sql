/****************************************************************

Get paid invoices with a paid_at date of more than 10 days ago
and which status is not paid.

****************************************************************/

select
    invoice_id,
    contract_id,
    created_at,
    status,
    paid_at,
    datediff(day, paid_at::date, current_date) as days_since_paid
from transformation.deel_public.invoices_snapshot
where
    status in  ('processing', 'pending')
    and paid_at is not null
    and dbt_valid_to is null
    and deleted_at is null
    and _fivetran_deleted = false
    and datediff(day, paid_at::date, current_date) > 10
order by
    created_at desc
