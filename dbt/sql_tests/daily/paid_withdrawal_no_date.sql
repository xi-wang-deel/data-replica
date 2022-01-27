/****************************************************************

Paid withdrawals with no paid_at.
deel_cards do not have a paid_at date.

****************************************************************/

select
    created_at,
    updated_at,
    withdrawal_id,
    transaction_id,
    payment_method,
    settlement_amount,
    settlement_currency
from transformation.deel_public.withdrawal_snapshot
where
    status = 'paid'
    and paid_at is null
    and payment_method != 'deel_card'
    and dbt_valid_to is null
    and _fivetran_deleted = false