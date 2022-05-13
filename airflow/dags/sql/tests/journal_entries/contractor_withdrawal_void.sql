select
    w.id as withdrawal,
    w.created_at::date as created_date
from
    raw.deel_public.withdrawal w
    join raw.deel_public.WithdrawalCancellations wc
        on wc.withdrawalid = w.id
where
    w.status = 'cancelled'
    and w.paid_at is not null
    and w._fivetran_deleted = false
    and wc._fivetran_deleted = false
    and w.created_at > '2021-01-01'
    and date_trunc('month', w.created_at) < date_trunc('month', current_date)
    and not exists (select 1 from raw.deel_accounting.journalentries j where type = 'CONTRACTOR_WITHDRAWAL_VOID' and try_cast(regexp_replace(j.reference, '[^0-9]+', '') as int) = w.id)