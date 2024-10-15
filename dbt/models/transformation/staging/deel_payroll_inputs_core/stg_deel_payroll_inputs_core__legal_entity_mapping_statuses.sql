-- stg_deel_payroll_inputs_core__legal_entity_mapping_statuses.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_inputs_core',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as entity_mapping_status_id,
        legal_entity_id,
        copied_from_legal_entity_id,

        -- Strings

        -- Numerics
        -- Booleans
        is_legal_entity_mapped,
        -- Dates

        -- Timestamps
        created_at,
        copied_from_legal_entity_at

        -- Semi-structured data

    from {{ source('deel_payroll_inputs_core', 'legal_entity_mapping_statuses') }}
    where _fivetran_deleted = false
)

select *
from final
