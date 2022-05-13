/****************************************************************

Paid invoices with no paid_at.

****************************************************************/


select
    created_at,
    updated_at,
    invoice_id,
    updated_at,
    status,
    paid_at
from raw.deel_public.invoice
where
    status = 'paid'
    and paid_at is null
    and _fivetran_deleted = false
    and deleted_at is null