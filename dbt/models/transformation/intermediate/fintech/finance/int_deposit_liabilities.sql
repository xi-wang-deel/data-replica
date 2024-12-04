-- int_deposit_liabilities

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with forex as (
    select
        fx_rate,
        conversion_date,
        to_currency,
        date_trunc(day, conversion_date) = current_date() as is_today_fx,
        date_trunc(day, conversion_date) = '2023-12-31' as is_2023_eoy_fx
    from {{ ref('int_forex') }}
    where
        date_trunc(day, conversion_date) = current_date()
        or date_trunc(day, conversion_date) = '2023-12-31'
),

contracts as (
    select
        contract_id,
        name as contract_name,
        status as contract_status
    from {{ ref('int_contracts') }}
),

eor as (
    select
        contract_id,
        contract_oid,
        invoice_id,
        parent_invoice_id,
        null as hourly_report_id,
        organization_id,
        legal_entity_id,
        organization_name,
        legal_entity_name,
        'eor' as type,
        status,
        parent_invoice_status,
        payment_currency,
        payment_amount,
        deposit_currency,
        amount,
        invoice_amount_usd,
        transaction_type,
        transacted_date,
        refund_for_contract_termination_from_date,
        is_contract_refunded_off_platform,
        is_money_received_at_missing,
        deposit_type
    from {{ ref('int_eor_deposit_liabilities') }}
),

shield as (
    select
        contract_id,
        contract_oid,
        invoice_id,
        parent_invoice_id,
        null as hourly_report_id,
        organization_id,
        legal_entity_id,
        organization_name,
        legal_entity_name,
        'shield' as type,
        status,
        parent_invoice_status,
        payment_currency,
        payment_amount,
        deposit_currency,
        amount,
        invoice_amount_usd,
        transaction_type,
        transacted_date,
        refund_for_contract_termination_from_date,
        false as is_contract_refunded_off_platform,
        is_money_received_at_missing,
        deposit_type
    from {{ ref('int_shield_deposit_liabilities') }}
),

gp as (
    select
        contract_id,
        contract_oid,
        invoice_id,
        parent_invoice_id,
        hourly_report_id,
        organization_id,
        legal_entity_id,
        organization_name,
        legal_entity_name,
        'gp' as type,
        status,
        parent_invoice_status,
        payment_currency,
        payment_amount,
        deposit_currency,
        amount,
        invoice_amount_usd,
        transaction_type,
        transacted_date,
        refund_for_contract_termination_from_date,
        null as is_contract_refunded_off_platform,
        is_money_received_at_missing,
        deposit_type
    from {{ ref('int_gp_deposit_liabilities') }}
),

unioned as (
    select *
    from eor

    union all

    select *
    from shield

    union all

    select *
    from gp
),

final as (
    select
    -- IDs
        {{ dbt_utils.generate_surrogate_key(['u.contract_id' , 'u.invoice_id','u.amount', 'u.deposit_type', 'u.hourly_report_id']) }}
            as deposits_liability_key,
        u.contract_id,
        u.contract_oid,
        u.invoice_id,
        u.parent_invoice_id,
        u.organization_id,
        u.legal_entity_id,
        -- Strings
        u.organization_name,
        u.legal_entity_name,
        c.contract_name,
        c.contract_status,
        u.type,
        u.status,
        u.parent_invoice_status,
        u.payment_currency,
        u.deposit_currency,
        u.transaction_type,
        u.deposit_type,

        -- Numerics
        u.payment_amount,
        u.amount,
        u.invoice_amount_usd,
        round((u.amount / fx.fx_rate), 2) as invoice_amount_usd_todays_fx_rate,
        fx.fx_rate,
        round((u.amount / fx_2023.fx_rate), 2) as invoice_amount_usd_fx_2023_eoy,
        fx_2023.fx_rate as fx_rate_2023_eoy,
        -- Booleans
        u.is_contract_refunded_off_platform,
        u.is_money_received_at_missing,

        -- Dates
        u.transacted_date,
        u.refund_for_contract_termination_from_date
    -- Timestamps

    from unioned as u
        left join forex as fx
            on
                u.deposit_currency = fx.to_currency
                and fx.is_today_fx

        left join forex as fx_2023
            on
                u.deposit_currency = fx_2023.to_currency
                and fx_2023.is_2023_eoy_fx

        inner join contracts as c
            on u.contract_id = c.contract_id
)

select *
from final
