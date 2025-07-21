-- stg_deel_vms__vendor_requisition_matching_results.sql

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
        id as vendor_requisition_matching_result_id,
        matching_request_id,
        vendor_id,
        organization_id,
        -- String
        status,
        -- Numerics
        match_score,
        -- Timestamps
        created_at,
        -- Semistructured data
        summary

    from
        {{ source('deel_vms', 'vendor_requisition_matching_results') }}
    where
        _fivetran_deleted = false
)

select *
from final
