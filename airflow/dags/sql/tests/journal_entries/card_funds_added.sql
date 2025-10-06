
select 
    w.id as withdrawal,
    w.created_at::date as created_date
from
    raw.deel_public.withdrawal w
    join raw.deel_public.transaction t
        on t.id = w.internal_tx_id
where
    w.payment_method = 'deel_card'
    and w.status = 'paid'
    and w.settlement_currency = 'USD'
    and t.transaction_type = 'pay_out'
    and t.deel_card_tx_id is not null
    and t.deleted_at is null
    and w._fivetran_deleted = false
    and t._fivetran_deleted = false
    and w.created_at > '2021-01-01'
    and date_trunc('month', w.created_at) < date_trunc('month', current_date)
    and not exists (select 1 from raw.deel_accounting.journalentries j where type = 'CARD_FUNDS_ADDED_TO_PROVIDER' and try_cast(regexp_replace(j.reference, '[^0-9]+', '') as int) = w.id)