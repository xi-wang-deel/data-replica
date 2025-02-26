-- stg_deel_vms__organization_vendors.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_vms',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as organization_vendor_id,
        public_id,
        organization_id,
        vendor_id,

        -- Strings
        status as organization_vendor_status,
        is_visible,

        -- Timestamps
        status_updated_at,
        created_at,
        updated_at

    from
        {{ source('deel_vms', 'organization_vendors') }}
    where
        _fivetran_deleted = false
)

select *
from final
