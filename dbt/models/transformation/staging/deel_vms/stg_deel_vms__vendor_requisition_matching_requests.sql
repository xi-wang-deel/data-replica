-- stg_deel_vms__vendor_requisition_matching_requests.sql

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
        id as vendor_requisition_matching_request_id,
        organization_id,
        requisition_id,

        -- Numerics
        total_matches,
        version,

        -- Semistructured data
        criteria_weights

    from
        {{ source('deel_vms', 'vendor_requisition_matching_requests') }}
    where
        _fivetran_deleted = false
)

select *
from final
