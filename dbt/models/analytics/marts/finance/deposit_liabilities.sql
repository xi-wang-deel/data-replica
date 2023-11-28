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
)
select
    {{ dbt_utils.generate_surrogate_key(['contract_id' , 'invoice_id','invoice_amount', 'hourly_report_id']) }} as deposits_liability_key,
    *
from final
