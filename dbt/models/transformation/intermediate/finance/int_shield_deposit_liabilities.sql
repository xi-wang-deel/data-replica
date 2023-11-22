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
        coalesce(root_invoice_id is null, false) as is_parent_invoice,
        shield_msa_invoice_id,
        type,
        status
    from {{ ref('stg_deel_public__invoice') }}
),

shield_deposits as (
    select
        ci.contract_id,
        ci.currency,
        ci.invoice_id,
        'shield_deposits' as deposit_name,
        'deposit' as category,
        ci.amount,
        ci.issued_at,
        ci.paid_at as transacted_at,
        c.contract_oid
    from
        invoices as ci
        inner join invoices as pi
            on ci.parent_invoice_id = pi.invoice_id
        left join invoices as shield_msa_invoices
            on pi.shield_msa_invoice_id = shield_msa_invoices.invoice_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on ci.contract_id = c.contract_id
        left join {{ ref('stg_deel_public__shield_deposit_refunds') }} as shield_deposit_refunds
            on c.contract_id = shield_deposit_refunds.contract_id
    where
        ci.type = 'SHIELD_DEPOSIT'
        and ci.is_parent_invoice = false
        and pi.is_parent_invoice = true
        and shield_msa_invoices.invoice_id is not null
        and (
            (shield_msa_invoices.status = 'paid' and ci.status = 'paid')
            or (shield_msa_invoices.status = 'refunded' and ci.status = 'failed')
            or (shield_msa_invoices.status = 'paid' and ci.status = 'refunded')
            or (shield_deposit_refunds.shield_deposit_refund_id is not null and shield_deposit_refunds.refunded_off_platform = true)
        )

),

shield_deposit_refunds as (
    select
        ci.contract_id,
        ci.currency as currency,
        ci.invoice_id as invoice_id,
        'shield_deposit_refunds' as deposit_name,
        'refund' as category,
        ci.amount * -1 as amount,
        ci.issued_at as issued_at,
        ci.updated_at as transacted_at,
        c.contract_oid

    from
        invoices as ci
        inner join invoices as pi
            on ci.parent_invoice_id = pi.invoice_id
        left join invoices as shield_msa_invoices
            on pi.shield_msa_invoice_id = shield_msa_invoices.invoice_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on ci.contract_id = c.contract_id
        left join {{ ref('stg_deel_public__shield_deposit_refunds') }} as shield_deposit_refunds
            on c.contract_id = shield_deposit_refunds.contract_id
    where
        ci.type = 'SHIELD_DEPOSIT'
        and ci.is_parent_invoice = false
        and pi.is_parent_invoice = true
        and shield_msa_invoices.invoice_id is not null
        and (
            (shield_msa_invoices.status = 'refunded' and ci.status = 'failed')
            or (shield_msa_invoices.status = 'paid' and ci.status = 'refunded')
            or (shield_deposit_refunds.shield_deposit_refund_id is not null and (
                shield_deposit_refunds.refunded_off_platform = true
                or (shield_deposit_refunds.refunded_off_platform = false and shield_deposit_refunds.refund_status = 'PAID')
            ))
        )
),

unioned as (
    select
        sd.contract_id,
        sd.contract_oid,
        sd.invoice_id,
        'shield' as type,
        sd.currency,
        sd.amount,
        sd.transacted_at
    from shield_deposits as sd

    union all

    select
        sdr.contract_id,
        sdr.contract_oid,
        sdr.invoice_id,
        'shield' as type,
        sdr.currency,
        sdr.amount,
        sdr.transacted_at
    from shield_deposit_refunds as sdr

),

final as (
    select
    -- IDs
        contract_id,
        contract_oid,
        invoice_id,
        -- Strings
        'shield' as type,
        currency,
        -- Numerics
        amount,
        iff(amount > 0, 'deposit', 'refund') as transaction_type,
        -- Booleans

        -- Dates
        to_date(transacted_at) as transacted_date

    from unioned
)

select *
from final
