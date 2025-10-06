select
    a.id as advance_id,
    a.createdat::date as created_date
from
    raw.deel_public.advances a
    join raw.deel_public.transaction t
        on t.advance_id = a.id
where
    a.approvedat is not null
    and a.declinedat is null
    and t.transaction_type = 'pay_in'
    and t.deleted_at is null
    and t.contract_id = -210
    and a._fivetran_deleted = false
    and t._fivetran_deleted = false
    and a.createdat > '2021-01-01'
    and date_trunc('month', a.createdat) < date_trunc('month', current_date)
    and not exists (select 1 from raw.deel_accounting.journalentries j where type = 'CONTRACTOR_ADVANCE' and try_cast(j.reference as int) = a.id)