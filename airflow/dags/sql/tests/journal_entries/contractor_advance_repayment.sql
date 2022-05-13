select
    r.id as repayments_id,
    r.createdat::date as created_date
from
    raw.deel_public.repayments r
where
    r.advanceid is not null
    and r.deletedat is null
    and r._fivetran_deleted = false
    and r.createdat > '2021-01-01'
    and date_trunc('month', r.createdat) < date_trunc('month', current_date)
    and not exists (select 1 from raw.deel_accounting.journalentries j where type = 'CONTRACTOR_ADVANCE_REPAYMENT' and try_cast(j.reference as int) = r.id)