-- int_treasury_vendors

{{ config(
    materialized = 'table',
    unique_key = 'vendor_id',
    schema = 'fintech',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['v.vendor_id', 'ba.vendor_bank_account_id']) }} as unique_key,
        v.vendor_id,
        ba.vendor_bank_account_id,
        v.deel_legal_entity_id,
        ba.creator_id,
        ba.payment_method_uuid,
        v.netsuite_id as vendor_netsuite_id,
        le.netsuite_id as legal_entity_netsuite_id,
        -- Strings
        ba.currency,
        ba.country,
        v.company_name,
        v.legal_name,
        ba.status as vendor_bank_account_status,
        v.status as vendor_status,
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        v.created_at,
        v.updated_at,
        v._fivetran_synced,
        -- Semi-structured data
        ba.payment_instructions
    from {{ ref('stg_deel_treasury__vendors') }} as v
        left join {{ ref('stg_deel_treasury__vendor_bank_accounts') }} as ba
            on v.vendor_id = ba.vendor_id
        left join {{ ref('stg_deel_treasury__legal_entities') }} as le
            on v.vendor_id = le.treasury_legal_entity_id
)

select *
from final
