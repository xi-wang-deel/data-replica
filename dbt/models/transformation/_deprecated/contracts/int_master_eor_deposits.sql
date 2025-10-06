-- int_master_eor_deposits.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly', 'eor'],
    enabled = false
) }}

-- List of all EOR and shield contracts
with contracts as (
    -- EOR or shielded contracts
    select
        eor.eor_contract_id,
        fc.contract_id,
        fc.currency,
        case
            when fc.contract_type = 'eor' then 'eor'
            when scs.contract_id is not null then 'shield'
        end as deposit_type

    from
        {{ ref('stg_deel_public__contract') }} as fc
        left join {{ ref('int_eor_contracts') }} as eor
            on fc.contract_id = eor.contract_id
        left join {{ ref('stg_deel_public__shield_contracts') }} as scs
            on fc.contract_id = scs.contract_id
    where
        fc.contract_type = 'eor'
        or scs.contract_id is not null
),

-- List of all contracts having Accrual or Severance deposits
accrual_and_severance_contracts as (
    select
        das.eor_contract_id,
        eor.contract_id,
        das.type
    from
        {{ ref('stg_deel_public_eor__deposit_accruals') }} as das
        inner join {{ ref('int_eor_contracts') }} as eor
            on das.eor_contract_id = eor.eor_contract_id
    where das.type in ('STANDARD', 'SEVERANCE')
),

-- Accrual EOR Deposits
accrual_deposits_amounts as (
    select
        adc.eor_contract_id,
        sum(hr.total_usd) as accrual_deposit_amount_usd,
        sum(hr.total) as accrual_deposit_amount,
        count(*) as count_accrual_deposit_installments_paid,
        min(i.issued_at) as accrual_deposit_first_invoice_issued_at,
        min(i.paid_at) as accrual_deposit_first_invoice_paid_at

    from
        accrual_and_severance_contracts as adc
        left join {{ ref('int_hourly_report') }} as hr
            on
                adc.contract_id = hr.contract_id
                and hr.type = 'deposit'
                and hr.description not ilike '%severance%'
        inner join {{ ref('base_invoices') }} as i
            on hr.invoice_id = i.invoice_id
    where
        adc.type = 'STANDARD'
        and hr.status = 'paid'
    group by 1
),

-- Severance EOR Deposits
severance_deposits_amounts as (
    select
        adc.eor_contract_id,
        sum(hr.total_usd) as severance_deposit_amount_usd,
        sum(hr.total) as severance_deposit_amount,
        count(*) as count_severance_deposit_installments_paid,
        min(i.issued_at) as severance_deposit_first_invoice_issued_at,
        min(i.paid_at) as severance_deposit_first_invoice_paid_at

    from
        accrual_and_severance_contracts as adc
        left join {{ ref('int_hourly_report') }} as hr
            on
                adc.contract_id = hr.contract_id
                and hr.type = 'deposit'
                and hr.description ilike '%severance%'
        inner join {{ ref('base_invoices') }} as i
            on hr.invoice_id = i.invoice_id
    where
        adc.type = 'SEVERANCE'
        and hr.status = 'paid'
    group by 1
),

-- Standard EOR Deposits
standard_deposits_amounts as (
    select
        ds.eor_contract_id,
        min(i.currency) as standard_deposit_currency,
        sum(i.amount_usd) as standard_deposit_amount_usd,
        sum(i.amount) as standard_deposit_amount,
        count(i.invoice_id) as count_standard_deposit_invoices_paid,
        min(i.issued_at) as standard_deposit_invoice_issued_at,
        min(i.paid_at) as standard_deposit_invoice_paid_at

    from
        {{ ref('stg_deel_public__deposits') }} as ds
        inner join {{ ref('base_invoices') }} as i
            on
                ds.invoice_id = i.invoice_id
                and i.type = 'EOR_DEPOSIT'
                and i.status = 'paid'
    where ds.eor_contract_id not in (select adc.eor_contract_id from accrual_and_severance_contracts as adc where adc.type = 'STANDARD')
    group by 1
),

-- Standard EOR deposits not yet paid on statuses: pending, open, processing
expected_standard_deposits as (
    select
        ds.eor_contract_id,
        min(i.currency) as expected_standard_deposit_currency,
        sum(i.amount_usd) as expected_standard_deposit_amount_usd,
        sum(i.amount) as expected_standard_deposit_amount,
        min(i.issued_at) as expected_standard_deposit_invoice_issued_at

    from
        {{ ref('stg_deel_public__deposits') }} as ds
        inner join {{ ref('base_invoices') }} as i
            on
                ds.invoice_id = i.invoice_id
                and i.type = 'EOR_DEPOSIT'
                and i.status in ('pending', 'open', 'processing')
    where ds.eor_contract_id not in (select adc.eor_contract_id from accrual_and_severance_contracts as adc where adc.type = 'STANDARD')
    group by 1
),

-- Standard EOR deposit refunds
standard_deposit_refunds as (
    select
        dr.eor_contract_id,
        min(case when child.invoice_id is null then i.currency else child.currency end) as standard_deposit_refund_currency,
        sum(case when child.invoice_id is null then i.amount_usd else child.amount_usd end) as standard_deposit_refund_amount_usd,
        sum(case when child.invoice_id is null then i.amount else child.amount end) as standard_deposit_refund_amount,
        count(coalesce(child.invoice_id, i.invoice_id)) as count_standard_deposit_refund_invoices_paid,
        min(case when child.invoice_id is null then i.issued_at else child.issued_at end) as standard_deposit_refund_invoice_issued_at,
        min(case when child.invoice_id is null then i.paid_at else child.paid_at end) as standard_deposit_refund_invoice_paid_at

    from
        {{ ref('stg_deel_public__eor_deposit_refunds') }} as dr
        inner join {{ ref('base_invoices') }} as i
            on
                dr.refund_invoice_id = i.invoice_id
                and i.status = 'paid'
        left join {{ ref('base_invoices') }} as child
            on i.invoice_id = child.parent_invoice_id
        left join {{ ref('int_hourly_report') }} as hr
            on
                child.invoice_id = hr.invoice_id
                and hr.type = 'deposit_refund'
    where
        hr.type = 'deposit_refund'
        or child.invoice_id is null
    group by 1
),

-- Accrual & severance deposit refunds
accrual_and_severance_deposit_refunds as (
    select
        dr.eor_contract_id,
        min(child.currency) as accrual_and_severance_deposit_refund_currency,
        sum(child.amount_usd) as accrual_and_severance_deposit_refund_amount_usd,
        sum(child.amount) as accrual_and_severance_deposit_refund_amount,
        count(child.invoice_id) as count_accrual_and_severance_deposit_refund_invoices_paid,
        min(child.issued_at) as accrual_and_severance_deposit_refund_invoice_issued_at,
        min(child.paid_at) as accrual_and_severance_deposit_refund_invoice_paid_at

    from
        {{ ref('stg_deel_public__eor_deposit_refunds') }} as dr
        inner join {{ ref('base_invoices') }} as i
            on
                dr.refund_invoice_id = i.invoice_id
                and i.status = 'paid'
        left join {{ ref('base_invoices') }} as child
            on i.invoice_id = child.parent_invoice_id
        inner join {{ ref('int_hourly_report') }} as hr
            on
                child.invoice_id = hr.invoice_id
                and hr.type = 'refund'
    where hr.type = 'refund'
    group by 1
),

-- Shield deposits
shield_deposits as (
    select
        fact_contracts.contract_id,
        min(child_invoices.currency) as shield_deposit_currency,
        sum(child_invoices.amount_usd) as shield_deposit_amount_usd,
        sum(child_invoices.amount) as shield_deposit_amount,
        count(child_invoices.invoice_id) as count_shield_deposit_invoices_paid,
        min(child_invoices.issued_at) as shield_deposit_first_invoice_issued_at,
        min(child_invoices.paid_at) as shield_deposit_first_invoice_paid_at

    from
        {{ ref('base_invoices') }} as child_invoices
        inner join {{ ref('base_invoices') }} as parent_invoices
            on child_invoices.parent_invoice_id = parent_invoices.invoice_id
        left join {{ ref('base_invoices') }} as shield_msa_invoices
            on parent_invoices.shield_msa_invoice_id = shield_msa_invoices.invoice_id
        left join {{ ref('stg_deel_public__contract') }} as fact_contracts
            on child_invoices.contract_id = fact_contracts.contract_id
        left join {{ ref('stg_deel_public__shield_deposit_refunds') }} as shield_deposit_refunds
            on fact_contracts.contract_id = shield_deposit_refunds.contract_id

    where
        child_invoices.type = 'SHIELD_DEPOSIT'
        and child_invoices.is_parent_invoice = false
        and parent_invoices.is_parent_invoice = true
        and shield_msa_invoices.invoice_id is not null
        and (
            (shield_msa_invoices.status = 'paid' and child_invoices.status = 'paid')
            or (shield_msa_invoices.status = 'refunded' and child_invoices.status = 'failed')
            or (shield_msa_invoices.status = 'paid' and child_invoices.status = 'refunded')
            or (shield_deposit_refunds.shield_deposit_refund_id is not null and shield_deposit_refunds.refunded_off_platform = true)
        )
    group by 1
),

-- Shield deposit refunds
shield_deposit_refunds as (
    select
        fact_contracts.contract_id,
        min(child_invoices.currency) as shield_deposit_refund_currency,
        sum(child_invoices.amount_usd) * -1 as shield_deposit_refund_amount_usd,
        sum(child_invoices.amount) * -1 as shield_deposit_refund_amount,
        count(child_invoices.invoice_id) as count_shield_deposit_refund_invoices_paid,
        min(child_invoices.updated_at) as shield_deposit_refund_paid_at -- this dimension is based on updated_at and we just assume that full amount was refunded on the date when invoice status changed to 'refunded'. May be not 100% accurate

    from
        {{ ref('base_invoices') }} as child_invoices
        inner join {{ ref('base_invoices') }} as parent_invoices
            on child_invoices.parent_invoice_id = parent_invoices.invoice_id
        left join {{ ref('base_invoices') }} as shield_msa_invoices
            on parent_invoices.shield_msa_invoice_id = shield_msa_invoices.invoice_id
        left join {{ ref('stg_deel_public__contract') }} as fact_contracts
            on child_invoices.contract_id = fact_contracts.contract_id
        left join {{ ref('stg_deel_public__shield_deposit_refunds') }} as shield_deposit_refunds
            on fact_contracts.contract_id = shield_deposit_refunds.contract_id

    where
        child_invoices.type = 'SHIELD_DEPOSIT'
        and child_invoices.is_parent_invoice = false
        and parent_invoices.is_parent_invoice = true
        and shield_msa_invoices.invoice_id is not null
        and (
            (shield_msa_invoices.status = 'refunded' and child_invoices.status = 'failed')
            or (shield_msa_invoices.status = 'paid' and child_invoices.status = 'refunded')
            or (shield_deposit_refunds.shield_deposit_refund_id is not null and shield_deposit_refunds.refunded_off_platform = true)
        )
    group by 1
),

final as (
    select
        c.contract_id,
        c.eor_contract_id,
        c.currency,
        c.deposit_type,
        case
            when ad.accrual_deposit_amount is not null then true
            when sd.standard_deposit_amount is not null then true
            when shd.shield_deposit_amount is not null then true
            when sda.severance_deposit_amount is not null then true
            when esd.expected_standard_deposit_amount is not null then true
            else false
        end as was_any_deposit_collected,

        --Accrual deposits
        ad.accrual_deposit_amount_usd,
        ad.accrual_deposit_amount,
        ad.count_accrual_deposit_installments_paid,
        ad.accrual_deposit_first_invoice_issued_at,
        ad.accrual_deposit_first_invoice_paid_at,

        --Severance deposits
        sda.severance_deposit_amount_usd,
        sda.severance_deposit_amount,
        sda.count_severance_deposit_installments_paid,
        sda.severance_deposit_first_invoice_issued_at,
        sda.severance_deposit_first_invoice_paid_at,

        --Standard deposits
        sd.standard_deposit_amount_usd,
        sd.standard_deposit_amount,
        sd.count_standard_deposit_invoices_paid,
        sd.standard_deposit_currency,
        sd.standard_deposit_invoice_issued_at,
        sd.standard_deposit_invoice_paid_at,

        -- Expected standard EOR deposits
        esd.expected_standard_deposit_currency,
        esd.expected_standard_deposit_amount_usd,
        esd.expected_standard_deposit_amount,
        esd.expected_standard_deposit_invoice_issued_at,

        -- Standard EOR Deposit refunds
        sdr.standard_deposit_refund_amount_usd,
        sdr.standard_deposit_refund_amount,
        sdr.count_standard_deposit_refund_invoices_paid,
        sdr.standard_deposit_refund_currency,
        sdr.standard_deposit_refund_invoice_issued_at,
        sdr.standard_deposit_refund_invoice_paid_at,

        -- Accrual & severance EOR Deposit refunds
        asdr.accrual_and_severance_deposit_refund_amount_usd,
        asdr.accrual_and_severance_deposit_refund_amount,
        asdr.count_accrual_and_severance_deposit_refund_invoices_paid,
        asdr.accrual_and_severance_deposit_refund_currency,
        asdr.accrual_and_severance_deposit_refund_invoice_issued_at,
        asdr.accrual_and_severance_deposit_refund_invoice_paid_at,

        -- Shield deposits
        shd.shield_deposit_currency,
        shd.shield_deposit_amount_usd,
        shd.shield_deposit_amount,
        shd.count_shield_deposit_invoices_paid,
        shd.shield_deposit_first_invoice_issued_at,
        shd.shield_deposit_first_invoice_paid_at,

        -- Shield deposit refunds
        shdr.shield_deposit_refund_currency,
        shdr.shield_deposit_refund_amount_usd,
        shdr.shield_deposit_refund_amount,
        shdr.shield_deposit_refund_paid_at,

        -- Net position
        coalesce(sd.standard_deposit_amount_usd, 0)
        + coalesce(sdr.standard_deposit_refund_amount_usd, 0) as standard_deposit_net_position_amount_usd,
        coalesce(shd.shield_deposit_amount_usd, 0)
        + coalesce(shdr.shield_deposit_refund_amount_usd, 0) as shield_deposit_net_position_amount_usd,
        coalesce(ad.accrual_deposit_amount_usd, 0)
        + coalesce(sda.severance_deposit_amount_usd, 0)
        + coalesce(sd.standard_deposit_amount_usd, 0)
        + coalesce(sdr.standard_deposit_refund_amount_usd, 0)
        + coalesce(asdr.accrual_and_severance_deposit_refund_amount_usd, 0)
        + coalesce(shd.shield_deposit_amount_usd, 0)
        + coalesce(shdr.shield_deposit_refund_amount_usd, 0) as total_deposit_net_position_amount_usd

    from
        contracts as c
        left join accrual_deposits_amounts as ad
            on c.eor_contract_id = ad.eor_contract_id
        left join severance_deposits_amounts as sda
            on c.eor_contract_id = sda.eor_contract_id
        left join standard_deposits_amounts as sd
            on c.eor_contract_id = sd.eor_contract_id
        left join standard_deposit_refunds as sdr
            on c.eor_contract_id = sdr.eor_contract_id
        left join accrual_and_severance_deposit_refunds as asdr
            on c.eor_contract_id = asdr.eor_contract_id
        left join expected_standard_deposits as esd
            on c.eor_contract_id = esd.eor_contract_id
        left join shield_deposits as shd
            on c.contract_id = shd.contract_id
        left join shield_deposit_refunds as shdr
            on c.contract_id = shdr.contract_id
)

select *
from final
