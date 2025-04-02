-- stg_deel_payroll_data_sync_hub__payroll_integrations.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_data_sync_hub',
    unique_key = 'payroll_integration_id',
    tags = ['daily']
) }}

with final as (
    select

        -- IDs
        id as payroll_integration_id,
        integration_maturity_id::string as integration_maturity_id,
        integration_owner_id::string as integration_owner_id,

        -- Strings
        country_code,
        vendor::string as vendor,

        -- Numerics
        -- Booleans
        has_self_serve_mapping,

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_payroll_data_sync_hub', 'payroll_integrations') }}
    where _fivetran_deleted = false
)

select *
from final
