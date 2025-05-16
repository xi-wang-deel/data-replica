-- stg_deel_vms__comments.sql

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
        id as comment_id,
        candidate_id,
        public_id,
        org_vendor_id,
        vendor_requisition_id,
        created_by as created_by_id,
        updated_by as updated_by_id,

        -- Strings
        sender_type,
        type,
        comment,

        -- Timestamps
        created_at,
        updated_at

    from
        {{ source('deel_vms', 'comments') }}
    where
        _fivetran_deleted = false
)

select *
from final
