-- stg_deel_vms__vendor_requisitions.sql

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
        id as vendor_requisition_id,
        public_id,
        organization_vendor_id,
        vendor_id,
        requisition_id,
        created_by as created_by_id,
        updated_by as updated_by_id,

        -- Strings
        fee_title,
        fee_description,

        -- Timestamps
        created_at,
        updated_at

    from
        {{ source('deel_vms', 'vendor_requisitions') }}
    where
        _fivetran_deleted = false
)

select *
from final
