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
from raw.deel_public.invoice
where
    status in ('processing', 'pending')
    and paid_at is not null
    and deleted_at is null
    and _fivetran_deleted = false
    and datediff(day, paid_at::date, current_date) > 10
order by
    created_at desc
