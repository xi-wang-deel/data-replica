-- prepaid_billing_client_contracts.sql

{{
  config(
    materialized = 'table',
    unique_key = 'prepaid_billing_client_contract_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        prepaid_billing_client_contract_id,
        organization_id,
        invoice_id,
        client_billing_entity_id,

        -- Strings
        contract_pdf_url,
        currency,
        status,
        billing_frequency,
        sync_reference,
        creation_method,

        -- Numerics
        prepaid_amount_total,
        amount_granted,

        -- Booleans

        -- Dates
        start_date,
        end_date,

        -- Timestamps
        created_at,
        canceled_at,
        updated_at

        -- Semi structured data
    from {{ ref('stg_deel_public__prepaid_billing_client_contracts') }}
)

select *
from final
