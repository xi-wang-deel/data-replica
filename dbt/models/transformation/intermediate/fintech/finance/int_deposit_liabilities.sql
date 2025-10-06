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
        date_trunc(day, conversion_date) = current_date() as is_fx_today,
        date_trunc(day, conversion_date) = '2023-12-31' as is_fx_2023_12,
        date_trunc(day, conversion_date) = '2024-03-31' as is_fx_2024_03,
        date_trunc(day, conversion_date) = '2024-06-30' as is_fx_2024_06,
        date_trunc(day, conversion_date) = '2024-09-30' as is_fx_2024_09,
        date_trunc(day, conversion_date) = '2024-12-31' as is_fx_2024_12
    from {{ ref('int_forex') }}
    where
        from_currency = 'USD' /* Currently, all rates are in USD. This condition is included in case it changes in the future */
        and (
            date_trunc(day, conversion_date) = current_date()
            or date_trunc(day, conversion_date) = '2023-12-31'
            or date_trunc(day, conversion_date) = '2024-03-31'
            or date_trunc(day, conversion_date) = '2024-06-30'
            or date_trunc(day, conversion_date) = '2024-09-30'
            or date_trunc(day, conversion_date) = '2024-12-31'
        )
),

forex_pivot as (
    select
    /*
        Each to_currency should be unique in the forex CTE, this CTE is not aggregating just doing the pivot
        This pivot aggregates the data so that each row represents a currency and its corresponding rates over time.
        */
        to_currency,
        max(iff(is_fx_today, fx_rate, null)) as todays_fx_rate,
        max(iff(is_fx_2023_12, fx_rate, null)) as fx_2023_12,
        max(iff(is_fx_2024_03, fx_rate, null)) as fx_2024_03,
        max(iff(is_fx_2024_06, fx_rate, null)) as fx_2024_06,
        max(iff(is_fx_2024_09, fx_rate, null)) as fx_2024_09,
        max(iff(is_fx_2024_12, fx_rate, null)) as fx_2024_12
    from forex
    group by all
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

        /* Each deposit and refund is calculated using today's exchange rate to determine the current liability. */
        round((u.amount / fx.todays_fx_rate), 2) as invoice_amount_usd_todays_fx_rate,
        fx.todays_fx_rate,

        /* Each deposit and refund is also calculated using specific historical exchange rates to determine historical liabilities and compare with NS data.*/
        round((u.amount / fx.fx_2023_12), 2) as invoice_amount_usd_fx_2023_12,
        round((u.amount / fx.fx_2024_03), 2) as invoice_amount_usd_fx_2024_03,
        round((u.amount / fx.fx_2024_06), 2) as invoice_amount_usd_fx_2024_06,
        round((u.amount / fx.fx_2024_09), 2) as invoice_amount_usd_fx_2024_09,
        round((u.amount / fx.fx_2024_12), 2) as invoice_amount_usd_fx_2024_12,
        -- Booleans
        u.is_contract_refunded_off_platform,
        u.is_money_received_at_missing,

        -- Dates
        u.transacted_date,
        u.refund_for_contract_termination_from_date
    -- Timestamps

    from unioned as u
        left join forex_pivot as fx
            on u.deposit_currency = fx.to_currency

        inner join contracts as c
            on u.contract_id = c.contract_id
)

select *
from final
