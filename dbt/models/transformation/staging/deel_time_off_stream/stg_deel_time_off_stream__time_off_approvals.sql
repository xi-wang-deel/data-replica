-- stg_deel_time_off_stream__time_off_approvals

{{
  config(
    materialized = 'view',
    schema = 'deel_time_off_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id::string as ID,
        id::string as time_off_approval_id,

        -- IDs
        organization_id::string as organization_id,
        time_off_id::string as time_off_id,
        approval_request_id::string as approval_request_id,
        reviewer_profile_id::string as reviewer_profile_id,
        uid::varchar as uid,
        approval_rule_id::string as approval_rule_id,

        -- Strings
        status as approval_status,
        comment,
        "_meta/op" as meta_op,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data
        activity_log,

        -- Other
        updated_at,
        flow_published_at,
        deleted_at,
        created_at

    from {{ source('deel_time_off_stream', 'time_off_approvals_live') }}
    where "_meta/op" != 'd'
)

select *
from final
