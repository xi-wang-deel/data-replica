select
    i.id as invoice_id,
    i.created_at::date as created_date,
    c.contract_type
from
    raw.deel_public.invoice i
    join raw.deel_public.contract c
        on i.contract_id = c.id
where
    i.status in ('cancelled', 'failed')
    and c.id > 0
    and i.deleted_at is null
    and i.amount > 0
    and i._fivetran_deleted = false
    and c._fivetran_deleted = false
    and i.created_at > '2021-01-01'
    and date_trunc('month', i.created_at) < date_trunc('month', current_date)
    and exists (select 1 from raw.deel_public.teams where name not ilike '%shield%' and isdeelshield = false and id = c.team_id)
    and not exists (select 1 from raw.deel_accounting.journalentries j where type = 'INVOICE_UPDATED' and try_cast(j.reference as int) = i.id)

union
select
    i.id as invoice_id,
    i.created_at::date as created_date,
    c.contract_type
from
    raw.deel_public.invoice i
    join raw.deel_public.contract c
        on i.contract_id = c.id
    join raw.deel_public.EORContracts ec
        on ec.ContractId = c.id
    join raw.deel_public.EORs eor
        on eor.id = ec.EORId
where
    c.contract_type = 'eor'
    and eor.country = 'US'
    and i.status in ('cancelled', 'failed')
    and c.id > 0
    and i.deleted_at is null
    and i.amount > 0
    and i._fivetran_deleted = false
    and c._fivetran_deleted = false
    and ec._fivetran_deleted = false
    and eor._fivetran_deleted = false
    and i.created_at > '2021-01-01'
    and date_trunc('month', i.created_at) < date_trunc('month', current_date)
    and exists (select 1 from raw.deel_public.teams where name not ilike '%shield%' and isdeelshield = false and id = c.team_id)
    and not exists (select 1 from raw.deel_accounting.journalentries j where type = 'INVOICE_UPDATED' and try_cast(j.reference as int) = i.id)