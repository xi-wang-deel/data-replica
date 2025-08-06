-- stg_deel_payroll_management_metadata.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_management',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as metadata_id,
        entity_id,
        organization_id

        -- Strings
        entity_type,
        key,
        searchable_value,


        -- Numerics
        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,

        -- Semi-structured data
        value

    from {{ source('deel_payroll_management', 'metadata') }}
    where
        _fivetran_deleted = false
)

select *
from final
