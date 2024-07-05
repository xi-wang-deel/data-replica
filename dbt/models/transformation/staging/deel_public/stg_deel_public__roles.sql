-- stg_deel_public__roles.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'role_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as role_id,
        organization_id,
        hris_org_structure_id,
        public_id,

        -- Strings
        role,
        type as role_type,
        name as role_name,
        description as role_description,
        role_scope,

        -- Semi-structured data
        permission_sets

    from {{ source('deel_public', 'roles') }}
    where
        _fivetran_deleted = false
)

select *
from final
