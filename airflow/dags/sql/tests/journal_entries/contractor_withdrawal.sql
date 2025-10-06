select
    w.id as withdrawal_id,
    w.created_at::date as created_date
from
    raw.deel_public.withdrawal w
    join raw.deel_public.transaction t
        on t.id = w.internal_tx_id
    join raw.deel_treasury.reconciliations r
        on r.deelplatformtype = 'Withdrawal'
        and r.deelplatformid = w.id
        and r.isreconciled = true
where
    w.status = 'paid'
    and t.deleted_at is null
    and w._fivetran_deleted = false
    and t._fivetran_deleted = false
    and r._fivetran_deleted = false
    and w.payment_method != 'deel_card'
    and w.created_at > '2021-01-01'
    and date_trunc('month', w.created_at) < date_trunc('month', current_date)
    and not exists (select 1 from raw.deel_accounting.journalentries j where type = 'CONTRACTOR_WITHDRAWAL' and try_cast(regexp_replace(j.reference, '[^0-9]+', '') as int) = w.id)