-- treasury_vendors

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    unique_key = 'vendor_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        unique_key,
        vendor_id,
        vendor_bank_account_id,
        deel_legal_entity_id,
        creator_id,
        payment_method_uuid,
        vendor_netsuite_id,
        legal_entity_netsuite_id,
        -- Strings
        currency,
        country,
        company_name,
        legal_name,
        vendor_bank_account_status,
        vendor_status,
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced,
        -- Semi-structured data
        payment_instructions
    from {{ ref('int_treasury_vendors') }}
)

select *
from final
