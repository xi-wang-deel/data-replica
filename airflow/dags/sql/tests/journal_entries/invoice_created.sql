-- select
--     i.id as invoice_id,
--     i.created_at::date as created_date,
--     c.contract_type,
--     null as country
-- from
--     raw.deel_public.invoice i
--     join raw.deel_public.contract c
--         on i.contract_id = c.id
--     left join raw.deel_public.off_cycles o
--         on o.invoice_id = i.id
--         and o._fivetran_deleted = false
-- where
--     c.id > 0
--     and i.amount > 0
--     and o.id is null
--     and i.deleted_at is null
--     and i._fivetran_deleted = false
--     and c._fivetran_deleted = false
--     and i.created_at > '2021-01-01'
--     and date_trunc('month', i.created_at) < date_trunc('month', current_date)
--     and exists (select 1 from raw.deel_public.teams where name not ilike '%shield%' and isdeelshield = false and id = c.team_id)
--     and not exists (select 1 from raw.deel_accounting.journalentries j where type = 'INVOICE_CREATED' and try_cast(j.reference as int) = i.id)

-- union
select
    i.id as invoice_id,
    i.created_at::date as created_date,
    c.contract_type,
    eor.country
from
    raw.deel_public.invoice i
    join raw.deel_public.contract c
        on i.contract_id = c.id
    join raw.deel_public.eorContracts ec
        on ec.contractid = c.id
    join raw.deel_public.eors eor
        on eor.id = ec.eorid
    left join raw.deel_public.off_cycles o
        on o.invoice_id = i.id
        and o._fivetran_deleted = false
where
    c.contract_type = 'eor'
    and eor.country = 'US'
    and c.id > 0
    and i.amount > 0
    and o.id is null
    and i.deleted_at is null
    and i._fivetran_deleted = false
    and c._fivetran_deleted = false
    and ec._fivetran_deleted = false
    and eor._fivetran_deleted = false
    and i.created_at > '2021-01-01'
    and date_trunc('month', i.created_at) < date_trunc('month', current_date)
    and exists (select 1 from raw.deel_public.teams where name not ilike '%shield%' and isdeelshield = false and id = c.team_id)
    and not exists (select 1 from raw.deel_accounting.journalentries j where type = 'INVOICE_CREATED' and try_cast(j.reference as int) = i.id)