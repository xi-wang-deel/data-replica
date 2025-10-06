select
    i.id as invoice_id,
    i.created_at::date as created_date
from
    raw.deel_public.invoice i
    join raw.deel_public.contract c
        on i.contract_id = c.id
where
    c.contract_type not in ('milestones', 'eor')
    and i.is_paid_to_contractor = true
    and i.deleted_at is null
    and c.id > 0
    and i.amount > 0
    and i.root_invoice_id is not null
    and i._fivetran_deleted = false
    and c._fivetran_deleted = false
    and i.created_at > '2021-01-01'
    and date_trunc('month', i.created_at) < date_trunc('month', current_date)
    and exists (select 1 from raw.deel_public.teams where name not ilike '%shield%' and isdeelshield = false and id = c.team_id)
    and not exists (select 1 from raw.deel_accounting.journalentries j where type = 'INVOICE_PAID_TO_CONTRACTOR' and try_cast(j.reference as int) = i.id)