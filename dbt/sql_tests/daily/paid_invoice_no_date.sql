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
from transformation.deel_public.invoices_snapshot
where
    status = 'paid'
    and paid_at is null
    and dbt_valid_to is null
    and _fivetran_deleted = false
    and deleted_at is null