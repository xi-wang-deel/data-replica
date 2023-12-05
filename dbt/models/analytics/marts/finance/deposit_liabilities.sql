-- eor_deposits.sql

{{
  config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "finance",
    tags = ["hourly"]
  )
}}

with eor as (
    select
        contract_id,
        contract_oid,
        invoice_id,
        null as hourly_report_id,
        organization_id,
        legal_entity_id,
        organization_name,
        legal_entity_name,
        'eor' as type,
        payment_currency,
        payment_amount,
        deposit_currency,
        invoice_amount,
        transaction_type,
        transacted_date
    from {{ ref('int_eor_deposit_liabilities') }}
),

shield as (
    select
        contract_id,
        contract_oid,
        invoice_id,
        null as hourly_report_id,
        organization_id,
        legal_entity_id,
        organization_name,
        legal_entity_name,
        'shield' as type,
        payment_currency,
        payment_amount,
        deposit_currency,
        invoice_amount,
        transaction_type,
        transacted_date
    from {{ ref('int_shield_deposit_liabilities') }}
),

gp as (
    select
        contract_id,
        contract_oid,
        invoice_id,
        hourly_report_id,
        organization_id,
        legal_entity_id,
        organization_name,
        legal_entity_name,
        'gp' as type,
        payment_currency,
        payment_amount,
        deposit_currency,
        invoice_amount,
        transaction_type,
        transacted_date
    from {{ ref('int_gp_deposit_liabilities') }}
),

final as (
    select *
    from eor

    union all

    select *
    from shield

    union all

    select *
    from gp
),

forex as (
    select
        fx_rate,
        conversion_date,
        to_currency
    from {{ ref('int_forex') }}
    where date_trunc(day, conversion_date) = current_date()
)

select
    -- IDs
    {{ dbt_utils.generate_surrogate_key(['f.contract_id' , 'f.invoice_id','f.invoice_amount', 'f.hourly_report_id']) }} as deposits_liability_key,
    f.contract_id,
    f.contract_oid,
    f.invoice_id,
    f.organization_id,
    f.legal_entity_id,
    -- Strings
    f.organization_name,
    f.legal_entity_name,
    f.type,
    f.payment_currency,
    f.deposit_currency,
    f.transaction_type,

    -- Numerics
    f.payment_amount,
    f.invoice_amount,
    round((f.invoice_amount / fx.fx_rate), 2) as invoice_amount_usd_todays_fx_rate,
    fx.fx_rate,
    -- Booleans

    -- Dates
    f.transacted_date
    -- Timestamps

from final as f
    inner join forex as fx
        on f.deposit_currency = fx.to_currency
