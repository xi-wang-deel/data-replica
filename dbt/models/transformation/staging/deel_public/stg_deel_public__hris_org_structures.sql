-- stg_deel_public__hris_org_structures.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'hris_org_structure_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as hris_org_structure_id,
        organization_id,
        external_id,

        -- Strings
        name as org_structure_name,
        type as org_structure_type,

        -- Numerics

        -- Booleans
        enable_roles as are_roles_enabled,
        is_multiselect,

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_public', 'hris_org_structures') }}
    where
        _fivetran_deleted = false
)

select *
from final
