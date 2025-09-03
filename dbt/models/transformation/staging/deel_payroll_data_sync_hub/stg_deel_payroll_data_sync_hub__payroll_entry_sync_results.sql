-- stg_deel_payroll_data_sync_hub__payroll_entry_sync_results.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_data_sync_hub',
    unique_key = 'payroll_entry_sync_result_id',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        id::string as payroll_entry_sync_result_id,
        payroll_entry_id::string as payroll_entry_id,
        payroll_component_id::string as payroll_component_id,
        payroll_event_id::string as payroll_event_id,
        organization_id::string as organization_id,
        request_id,
        legal_entity_id::string as legal_entity_id,

        -- Strings
        -- Numerics
        -- Booleans
        is_success,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_payroll_data_sync_hub', 'payroll_entry_sync_results') }}
    where _fivetran_deleted = false
)

select *
from final
