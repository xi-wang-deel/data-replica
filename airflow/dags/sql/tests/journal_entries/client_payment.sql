select
    i.id as invoice_id,
    i.created_at::date as created_date,
    c.contract_type
from
    raw.deel_public.invoice i
    join raw.deel_public.contract c
        on i.contract_id = c.id
        and c._fivetran_deleted = false
        and i._fivetran_deleted = false
    join raw.deel_treasury.reconciliations r
        on r.deelplatformtype = 'Invoice'
        and r.deelplatformid = i.id
        and r.isreconciled = true
        and r._fivetran_deleted = false
where
    i.status = 'paid'
    and i.deleted_at is null
    and i.amount > 0
    and i.root_invoice_id is null
    and i.created_at > '2021-01-01'
    and date_trunc('month', i.created_at) < date_trunc('month', current_date)
    and exists (select 1 from raw.deel_public.teams where name not ilike '%shield%' and isdeelshield = false and id = c.team_id)
    and not exists (select 1 from raw.deel_accounting.journalentries j where type = 'CLIENT_PAYMENT' and try_cast(j.reference as int) = i.id)

union
select
    i.id as invoice_id,
    i.created_at::date as created_date,
    c.contract_type
from
    raw.deel_public.invoice i
    join raw.deel_public.contract c
        on i.contract_id = c.id
        and i._fivetran_deleted = false
        and c._fivetran_deleted = false
    join raw.deel_public.EORContracts ec
        on ec.ContractId = c.id
        and ec._fivetran_deleted = false
    join raw.deel_public.EORs eor
        on eor.id = ec.EORId
        and eor._fivetran_deleted = false
    join raw.deel_treasury.reconciliations r
        on r.deelplatformtype = 'Invoice'
        and r.deelplatformid = i.id
        and r.isreconciled = true
        and r._fivetran_deleted = false
where
    c.contract_type = 'eor'
    and eor.country = 'US'
    and i.status = 'paid'
    and i.deleted_at is null
    and i.amount > 0
    and i.root_invoice_id is null
    and i.created_at > '2021-01-01'
    and date_trunc('month', i.created_at) < date_trunc('month', current_date)
    and exists (select 1 from raw.deel_public.teams where name not ilike '%shield%' and isdeelshield = false and id = c.team_id)
    and not exists (select 1 from raw.deel_accounting.journalentries j where type = 'CLIENT_PAYMENT' and try_cast(j.reference as int) = i.id)