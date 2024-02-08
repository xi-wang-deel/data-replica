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
        i.payment_amount as deposit_payment_amount,
        i.payment_currency,
        i.transaction_id,
        teams.organization_id,
        o.name as organization_name,
        le.legal_entity_id,
        le.name as legal_entity_name,
        ec.refunded_off_platform_at is not null as is_contract_refunded_off_platform,
        i.money_received_at is null as is_money_received_at_missing,
        -- determine if invoice for given contract has standard and/or severance deposit line items
        count_if(
            -- standard accrual deposit
            (hr.type = 'deposit' and hr.deposit_accrual_type = 'STANDARD')
            -- standard one-off/amendment deposit
            or (hr.type = 'deposit' and hr.deposit_id is not null)
            -- standard deposit
            or (hr.type != 'deposit' and hr.deposit_id is not null)
        ) > 0 as is_standard_eor_deposit,
        -- severance accrual deposit
        count_if(hr.type = 'deposit' and hr.deposit_accrual_type = 'SEVERANCE') > 0 as is_severance_eor_deposit
    from {{ ref('stg_deel_public__contract') }} as c
        inner join {{ ref('stg_deel_public__teams') }} as teams
            on c.team_id = teams.team_id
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
        left join {{ ref('stg_deel_public__organizations') }} as o
            on teams.organization_id = o.organization_id
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on
                teams.organization_id = le.organization_id
                and c.client_legal_entity_id = le.legal_entity_id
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
        ri.money_received_at,
        ri.payment_currency,
        ri.payment_amount as refund_payment_amount,
        teams.organization_id,
        o.name as organization_name,
        le.legal_entity_id,
        le.name as legal_entity_name,
        ec.refunded_off_platform_at is not null as is_contract_refunded_off_platform
    from {{ ref('stg_deel_public__contract') }} as c
        inner join {{ ref('stg_deel_public__teams') }} as teams
            on c.team_id = teams.team_id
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
        left join {{ ref('stg_deel_public__organizations') }} as o
            on teams.organization_id = o.organization_id
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on
                teams.organization_id = le.organization_id
                and c.client_legal_entity_id = le.legal_entity_id
    where c.contract_type = 'eor'

),

unioned as (
    select
        contract_oid,
        contract_id,
        invoice_id,
        currency,
        deposit_paid as invoice_amount,
        date_trunc(day, to_date(invoice_money_received_at)) as transacted_date,
        payment_currency,
        deposit_payment_amount as payment_amount,
        organization_id,
        organization_name,
        legal_entity_id,
        legal_entity_name,
        is_contract_refunded_off_platform,
        is_money_received_at_missing,
        'deposit' as transaction_type,
        is_standard_eor_deposit,
        is_severance_eor_deposit
    from deposit_paid

    union all

    select
        contract_oid,
        contract_id,
        credit_note_invoice_id as invoice_id,
        currency,
        credit_note_amount as invoice_amount,
        date_trunc(day, to_date(credit_note_issue_date)) as transacted_date,
        payment_currency,
        refund_payment_amount as payment_amount,
        organization_id,
        organization_name,
        legal_entity_id,
        legal_entity_name,
        is_contract_refunded_off_platform,
        null as is_money_received_at_missing,
        'refund' as transaction_type,
        null as is_standard_eor_deposit,
        null as is_severance_eor_deposit
    from deposit_refund
),

final as (
    select
        -- ids
        contract_id,
        contract_oid,
        invoice_id,
        organization_id,
        legal_entity_id,

        -- strings
        organization_name,
        legal_entity_name,
        'eor' as type,
        payment_currency,
        currency as deposit_currency,
        transaction_type,

        -- numerics
        payment_amount,
        invoice_amount,

        -- booleans
        is_contract_refunded_off_platform,
        is_money_received_at_missing,
        is_standard_eor_deposit,
        is_severance_eor_deposit,

        -- dates
        date_trunc(day, to_date(transacted_date)) as transacted_date

    from unioned
)

select *
from final
