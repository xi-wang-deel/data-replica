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
        approved_at::timestamp_ntz as approved_at,
        rejected_at::timestamp_ntz as rejected_at,
        -- Semi-structured data

    from {{ source('deel_public_stream', 'admin_role_approvals') }}
    where "_meta/op" != 'd'
)

select *
from final
