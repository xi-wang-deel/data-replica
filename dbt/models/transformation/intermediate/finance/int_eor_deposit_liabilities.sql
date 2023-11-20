-- int_eor_deposit_liabilities

{{
  config(
    materialized = 'table',
    schema = 'finance',
    tags = ['hourly']
  )
}}

with deposit_paid as (
    select
        c.contract_oid,
        c.contract_id,
        coalesce(i.currency, c.currency) as currency,
        coalesce(sum(hr.total), 0) as deposit_paid,
        i.invoice_id,
        i.issued_at as invoice_issue_date,
        i.money_received_at as invoice_money_received_at,
        i.transaction_id
    from {{ ref('stg_deel_public__contract') }} as c
        inner join {{ ref('stg_deel_public__eor_contracts') }} as ec
            on c.contract_id = ec.contract_id
        inner join {{ ref('stg_deel_public_eor__eors') }} as eors
            on
                ec.eor_id = eors.eor_id
                and (eors.is_affiliate = true or eors.is_deel = true)
        inner join {{ ref('stg_deel_public__hourly_report') }} as hr
            on
                c.contract_id = hr.contract_id
                and (hr.type = 'deposit' or hr.deposit_id is not null)
                and hr.deleted_at is null
                and hr.status = 'paid'
        inner join {{ ref('stg_deel_public__invoice') }} as i
            on
                hr.invoice_id = i.invoice_id
                and i.status = 'paid'
                and i.deleted_at is null
    where c.contract_type = 'eor'
    group by all
),

deposit_refund as (
    select
        c.contract_oid,
        c.contract_id,
        ri.invoice_id as credit_note_invoice_id,
        coalesce(ri.currency, c.currency) as currency,
        ri.amount as credit_note_amount,
        ri.issued_at as credit_note_issue_date,
        ri.money_received_at
    from {{ ref('stg_deel_public__contract') }} as c
        inner join {{ ref('stg_deel_public__eor_contracts') }} as ec
            on c.contract_id = ec.contract_id
        inner join {{ ref('stg_deel_public_eor__eors') }} as eors
            on
                ec.eor_id = eors.eor_id
                and (eors.is_affiliate = true or eors.is_deel = true)
        inner join {{ ref('stg_deel_public__eor_deposit_refunds') }} as edr
            on
                ec.eor_contract_id = edr.eor_contract_id
                and edr.deleted_at is null
        inner join {{ ref('stg_deel_public__invoice') }} as ri
            on
                edr.refund_invoice_id = ri.root_invoice_id
                and ri.deleted_at is null
    where c.contract_type = 'eor'

),

final as (
    select
        -- ids
        coalesce(dp.contract_id, dr.contract_id) as contract_id,
        coalesce(dp.contract_oid, dr.contract_oid) as contract_oid,
        coalesce(dp.invoice_id, dr.credit_note_invoice_id) as invoice_id,

        -- strings
        'eor' as type,
        coalesce(dp.currency, dr.currency) as currency,

        -- numerics
        coalesce(dp.deposit_paid, dr.credit_note_amount) as amount,
        case when amount > 0 then 'deposit' else 'refund' end as transaction_type,

        -- booleans

        -- dates
        date_trunc(day, to_date(coalesce(dp.invoice_money_received_at, dr.credit_note_issue_date))) as transacted_at

    from deposit_paid as dp
        full outer join deposit_refund as dr
            on dp.contract_oid = dr.contract_oid and dp.invoice_id = dr.credit_note_invoice_id
    order by coalesce(dp.contract_oid, dr.contract_oid)
)

select *
from final
