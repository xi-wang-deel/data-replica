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
        public_id as role_uuid,
        organization_id,
        hris_org_structure_id,

        -- Strings
        role,  -- DEPRECATED, do not use!
        type as role_type,
        trim(name) as role_name,
        description as role_description,
        role_scope,

        -- Timestamps
        _record_merged_at::timestamp_tz as fivetran_synced_at,
        created_at::timestamp_tz as role_created_at,
        updated_at::timestamp_tz as role_updated_at,

        -- Semi-structured data
        permission_sets

    from {{ source('deel_public_stream', 'roles') }}
    where
        "_meta/op" != 'd'
        and {{ filter_out_test_org_id('organization_id') }}
)

select *
from final
