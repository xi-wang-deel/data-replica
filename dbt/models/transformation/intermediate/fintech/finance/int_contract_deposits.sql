-- int_contract_deposits

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with deposits as (
    select
        *,
        transaction_type = 'refund' as is_refund,
        transaction_type = 'deposit' as is_deposit
    from {{ ref('int_deposit_liabilities') }}
),

final as (
    select
        -- IDs
        contract_id,
        contract_oid,
        organization_id,
        -- Strings
        type,
        -- Numerics
        sum(iff(is_refund, invoice_amount_usd_todays_fx_rate, 0)) as refund_amount_usd,
        sum(iff(is_refund and transacted_date >= refund_for_contract_termination_from_date, invoice_amount_usd_todays_fx_rate, 0))
            as refund_for_contract_termination_amount_usd,
        sum(
            iff(
                is_refund and (transacted_date < refund_for_contract_termination_from_date or refund_for_contract_termination_from_date is null),
                invoice_amount_usd_todays_fx_rate,
                0
            )
        ) as refund_before_contract_termination_amount_usd,
        sum(iff(is_deposit and deposit_type = 'standard_accrual', invoice_amount_usd_todays_fx_rate, 0)) as deposit_standard_accrual_amount_usd,
        sum(iff(is_deposit and deposit_type = 'double_refund_repayment', invoice_amount_usd_todays_fx_rate, 0))
            as deposit_refund_repayment_amount_usd,
        sum(iff(is_deposit and deposit_type = 'standard', invoice_amount_usd_todays_fx_rate, 0)) as deposit_standard_amount_usd,
        sum(iff(is_deposit, invoice_amount_usd_todays_fx_rate, 0)) as deposit_amount_usd,
        sum(invoice_amount_usd_todays_fx_rate) as net_amount_usd,
        -- Booleans
        -- Dates
        -- Timestamps
        min(iff(is_deposit, transacted_date, null)) as first_deposit_date,
        max(iff(is_deposit, transacted_date, null)) as last_deposit_date,
        min(iff(is_refund, transacted_date, null)) as first_refund_date,
        max(iff(is_refund, transacted_date, null)) as last_refund_date,
        max(iff(is_refund, refund_for_contract_termination_from_date, null)) as refund_for_contract_termination_from_date
    from deposits
    group by all
)

select *
from final
