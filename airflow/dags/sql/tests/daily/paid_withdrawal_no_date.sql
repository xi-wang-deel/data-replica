/****************************************************************

Paid withdrawals with no paid_at.
deel_cards do not have a paid_at date.

****************************************************************/

select
    id,
    created_at,
    updated_at,
    payment_method,
    settlement_amount,
    settlement_currency
from raw.deel_public.withdrawal
where
    status = 'paid'
    and paid_at is null
    and payment_method != 'deel_card'
    and _fivetran_deleted = false