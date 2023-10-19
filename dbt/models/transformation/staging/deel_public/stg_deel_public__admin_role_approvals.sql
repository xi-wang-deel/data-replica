-- stg_deel_public__admin_role_approvals.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as admin_role_approval_id,
        approver_id,
        admin_role_request_id,
        -- Strings
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        approved_at,
        rejected_at
        -- Semi-structured data

    from {{ source('deel_public', 'admin_role_approvals') }}
    where _fivetran_deleted = false
)

select *
from final
