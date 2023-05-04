{{ config(
    materialized = "table",
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

with eor_contracts as (
    select
        eor.eor_contract_id,
        fc.contract_id,
        fc.currency
    from {{ ref('base_eor_contracts') }} eor
    join {{ ref('stg_public__contract') }} fc
        on fc.contract_id = eor.contract_id
),

accrual_deposits_contracts as (
    select
        das.eor_contract_id,
        eor.contract_id
    from {{ active_snapshot('eor_deposit_accruals_snapshot') }} das
    join {{ ref('base_eor_contracts') }} eor
        on eor.eor_contract_id = das.eor_contract_id
    where das.type = 'STANDARD'
),

accrual_deposits_amounts as (
    select
        adc.eor_contract_id,
        sum(hr.total_usd) as accrual_deposit_amount_usd,
        sum(hr.total) as accrual_deposit_amount,
        sum(case when i.money_received_at is not null then hr.total end) as accrual_deposit_amount_money_received,
        sum(case when i.money_received_at is not null then hr.total_usd end) as accrual_deposit_amount_usd_money_received,
        count(*) as count_accrual_deposit_installments_paid,
        min(i.issued_at) as accrual_deposit_first_invoice_issued_at,
        min(i.paid_at) as accrual_deposit_first_invoice_paid_at

    from accrual_deposits_contracts adc
    left join {{ ref('int_hourly_report') }} hr
        on hr.contract_id = adc.contract_id and hr.type = 'deposit'
    join {{ ref('base_invoices') }} i on i.invoice_id = hr.invoice_id

    where
        hr.status = 'paid'
    group by 1
),

standard_deposits_amounts as (
    select
        ds.eor_contract_id,
        min(i.currency) as standard_deposit_currency,
        sum(i.amount_usd) as standard_deposit_amount_usd,
        sum(i.amount) as standard_deposit_amount,
        sum(case when i.money_received_at is not null then i.amount_usd end) as standard_deposit_amount_usd_money_received,
        sum(case when i.money_received_at is not null then i.amount end) as standard_deposit_amount_money_received,
        count(i.invoice_id) as count_standard_deposit_invoices_paid,
        min(i.issued_at) as standard_deposit_invoice_issued_at,
        min(i.paid_at) as standard_deposit_invoice_paid_at

    from {{ active_snapshot('eor_deposits_snapshot') }} ds
    join {{ ref('base_invoices') }} i on i.invoice_id = ds.invoice_id and i.type = 'EOR_DEPOSIT' and i.status = 'paid'

    where ds.eor_contract_id not in (select adc.eor_contract_id from accrual_deposits_contracts adc)
    group by 1
),

deposit_refunds as (
    select
        dr.eor_contract_id,
        min(i.currency) as deposit_refund_currency,
        sum(i.amount_usd) as deposit_refund_amount_usd,
        sum(i.amount) as deposit_refund_amount,
        count(i.invoice_id) as count_deposit_refund_invoices_paid,
        min(i.issued_at) as deposit_refund_invoice_issued_at,
        min(i.paid_at) as deposit_refund_invoice_paid_at

    from {{ active_snapshot('eor_deposit_refunds_snapshot') }} dr
    join {{ ref('base_invoices') }} i on i.invoice_id = dr.refund_invoice_id and i.status = 'paid'
    group by 1
),

-- Standard deposits not yet paid on statuses: pending, open, processing
expected_standard_deposits as (
    select
        ds.eor_contract_id,
        min(i.currency) as expected_standard_deposit_currency,
        sum(i.amount_usd) as expected_standard_deposit_amount_usd,
        sum(i.amount) as expected_standard_deposit_amount,
        min(i.issued_at) as expected_standard_deposit_invoice_issued_at

    from {{ active_snapshot('eor_deposits_snapshot') }} ds
    join {{ ref('base_invoices') }} i on i.invoice_id = ds.invoice_id and i.type = 'EOR_DEPOSIT' and i.status in ('pending', 'open', 'processing')

    where ds.eor_contract_id not in (select adc.eor_contract_id from accrual_deposits_contracts adc)
    group by 1
)

    select
        eor.eor_contract_id,
        eor.contract_id,
        eor.currency,
        case
            when ad.accrual_deposit_amount is not null then true
            when sd.standard_deposit_amount is not null then true
        else false
        end as was_any_deposit_collected,

        --Accrual deposits
        ad.accrual_deposit_amount_usd,
        ad.accrual_deposit_amount,
        ad.accrual_deposit_amount_money_received,
        ad.accrual_deposit_amount_usd_money_received,
        ad.count_accrual_deposit_installments_paid,
        ad.accrual_deposit_first_invoice_issued_at,
        ad.accrual_deposit_first_invoice_paid_at,

        --Standard deposits
        sd.standard_deposit_amount_usd,
        sd.standard_deposit_amount,
        sd.standard_deposit_amount_usd_money_received,
        sd.standard_deposit_amount_money_received,
        sd.count_standard_deposit_invoices_paid,
        sd.standard_deposit_currency,
        sd.standard_deposit_invoice_issued_at,
        sd.standard_deposit_invoice_paid_at,

        -- Deposit refunds
        dr.deposit_refund_amount_usd,
        dr.deposit_refund_amount,
        dr.count_deposit_refund_invoices_paid,
        dr.deposit_refund_currency,
        dr.deposit_refund_invoice_issued_at,
        dr.deposit_refund_invoice_paid_at,

        -- Expected standard deposits
        esd.expected_standard_deposit_currency,
        esd.expected_standard_deposit_amount_usd,
        esd.expected_standard_deposit_amount,
        esd.expected_standard_deposit_invoice_issued_at,

        -- Net position
        coalesce(ad.accrual_deposit_amount_usd, 0) + coalesce(sd.standard_deposit_amount_usd, 0) + coalesce(dr.deposit_refund_amount_usd, 0) as deposit_net_position_amount_usd

    from
        eor_contracts eor
            left join accrual_deposits_amounts ad
                on ad.eor_contract_id = eor.eor_contract_id
            left join standard_deposits_amounts sd
                on sd.eor_contract_id = eor.eor_contract_id
            left join deposit_refunds dr
                on dr.eor_contract_id = eor.eor_contract_id
            left join expected_standard_deposits esd
                on esd.eor_contract_id = eor.eor_contract_id
