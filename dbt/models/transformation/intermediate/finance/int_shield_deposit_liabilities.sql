-- int_shield_deposit_liabilities

{{
  config(
    materialized = 'table',
    schema = 'finance',
    tags = ['hourly']
  )
}}

with
invoices as (
    select
        contract_id,
        currency,
        invoice_id,
        amount,
        issued_at,
        updated_at,
        paid_at,
        root_invoice_id as parent_invoice_id,
        is_parent_invoice,
        shield_msa_invoice_id,
        type,
        status,
        payment_amount,
        payment_currency
    from {{ ref('stg_deel_public__invoice') }}
),

shield_deposits as (
    select
        ci.contract_id,
        ci.currency as deposit_currency,
        ci.invoice_id,
        'shield_deposits' as deposit_name,
        'deposit' as category,
        ci.amount as invoice_amount,
        ci.issued_at,
        ci.paid_at as transacted_at,
        c.contract_oid,
        ci.payment_amount,
        ci.payment_currency,
        le.legal_entity_id,
        le.name as legal_entity_name,
        teams.organization_id,
        o.name as organization_name
    from
        invoices as ci
        inner join invoices as pi
            on ci.parent_invoice_id = pi.invoice_id
        left join invoices as shield_msa_invoices
            on pi.shield_msa_invoice_id = shield_msa_invoices.invoice_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on ci.contract_id = c.contract_id
        inner join {{ ref('stg_deel_public__teams') }} as teams
            on c.team_id = teams.team_id
        left join {{ ref('stg_deel_public__shield_deposit_refunds') }} as shield_deposit_refunds
            on c.contract_id = shield_deposit_refunds.contract_id
        inner join {{ ref('stg_deel_public__organizations') }} as o
            on teams.organization_id = o.organization_id
        inner join {{ ref('stg_deel_public__shield_contracts') }} as sadc
            on c.contract_id = sadc.contract_id
        inner join {{ ref('stg_deel_public__shield_agreements') }} as sad
            on sadc.shield_agreement_datum_id = sad.shield_agreement_id
        inner join {{ ref('stg_deel_public__legal_entities') }} as le
            on sad.client_legal_entity_id = le.legal_entity_id
    where
        ci.type = 'SHIELD_DEPOSIT'
        and ci.is_parent_invoice = false
        and pi.is_parent_invoice = true
        and shield_msa_invoices.invoice_id is not null
        -- filter logic given by engineer on Shield team
        and (
            (shield_msa_invoices.status = 'paid' and ci.status = 'paid')
            or (shield_msa_invoices.status = 'refunded' and ci.status = 'failed')
            or (shield_msa_invoices.status = 'paid' and ci.status = 'refunded')
            or (shield_deposit_refunds.shield_deposit_refund_id is not null and (
                -- refunded off platform
                shield_deposit_refunds.refunded_off_platform = true
                -- refunded on platform
                or (shield_deposit_refunds.refunded_off_platform = false and shield_deposit_refunds.refund_status = 'PAID')
            ))
        )

),

shield_deposit_refunds as (
    select
        ci.contract_id,
        ci.currency as deposit_currency,
        ci.invoice_id as invoice_id,
        'shield_deposit_refunds' as deposit_name,
        'refund' as category,
        ci.amount * -1 as invoice_amount,
        ci.issued_at as issued_at,
        ci.updated_at as transacted_at,
        c.contract_oid,
        ci.payment_amount,
        ci.payment_currency,
        le.legal_entity_id,
        le.name as legal_entity_name,
        teams.organization_id,
        o.name as organization_name
    from
        invoices as ci
        inner join invoices as pi
            on ci.parent_invoice_id = pi.invoice_id
        left join invoices as shield_msa_invoices
            on pi.shield_msa_invoice_id = shield_msa_invoices.invoice_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on ci.contract_id = c.contract_id
        inner join {{ ref('stg_deel_public__teams') }} as teams
            on c.team_id = teams.team_id
        left join {{ ref('stg_deel_public__shield_deposit_refunds') }} as shield_deposit_refunds
            on c.contract_id = shield_deposit_refunds.contract_id
        inner join {{ ref('stg_deel_public__organizations') }} as o
            on teams.organization_id = o.organization_id
        inner join {{ ref('stg_deel_public__shield_contracts') }} as sadc
            on c.contract_id = sadc.contract_id
        inner join {{ ref('stg_deel_public__shield_agreements') }} as sad
            on sadc.shield_agreement_datum_id = sad.shield_agreement_id
        inner join {{ ref('stg_deel_public__legal_entities') }} as le
            on sad.client_legal_entity_id = le.legal_entity_id
    where
        ci.type = 'SHIELD_DEPOSIT'
        and ci.is_parent_invoice = false
        and pi.is_parent_invoice = true
        and shield_msa_invoices.invoice_id is not null
        -- filter logic given by engineer on Shield team
        and (
            (shield_msa_invoices.status = 'refunded' and ci.status = 'failed')
            or (shield_msa_invoices.status = 'paid' and ci.status = 'refunded')
            or (shield_deposit_refunds.shield_deposit_refund_id is not null and (
                -- refunded off platform
                shield_deposit_refunds.refunded_off_platform = true
                -- refunded on platform
                or (shield_deposit_refunds.refunded_off_platform = false and shield_deposit_refunds.refund_status = 'PAID')
            ))
        )
),

unioned as (
    select
        sd.contract_id,
        sd.contract_oid,
        sd.invoice_id,
        sd.legal_entity_id,
        sd.organization_id,
        sd.legal_entity_name,
        sd.organization_name,
        'shield' as type,
        sd.payment_amount,
        sd.payment_currency,
        sd.deposit_currency,
        sd.invoice_amount,
        sd.transacted_at,
        'standard' as deposit_type
    from shield_deposits as sd

    union all

    select
        sdr.contract_id,
        sdr.contract_oid,
        sdr.invoice_id,
        sdr.legal_entity_id,
        sdr.organization_id,
        sdr.legal_entity_name,
        sdr.organization_name,
        'shield' as type,
        sdr.payment_amount,
        sdr.payment_currency,
        sdr.deposit_currency,
        sdr.invoice_amount,
        sdr.transacted_at,
        null as deposit_type
    from shield_deposit_refunds as sdr

),

final as (
    select
    -- IDs
        contract_id,
        contract_oid,
        invoice_id,
        legal_entity_id,
        organization_id,
        -- Strings
        legal_entity_name,
        organization_name,
        'shield' as type,
        payment_currency,
        deposit_currency,
        deposit_type,
        -- Numerics
        payment_amount,
        invoice_amount,
        iff(invoice_amount > 0, 'deposit', 'refund') as transaction_type,
        -- Booleans

        -- Dates
        to_date(transacted_at) as transacted_date

    from unioned
)

select *
from final
