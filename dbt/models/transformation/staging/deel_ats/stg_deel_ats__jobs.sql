-- stg_deel_ats__jobs

{{
  config(
    materialized = 'view',
    schema = 'deel_ats',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as jobs_id,

        -- IDs
        closure_reason_id,
        approval_rule_id,
        duplicated_from_id,
        current_compensation_id,
        created_by_hris_organization_user_id,
        updated_by_hris_organization_user_id,
        organization_id,
        approval_request_id,

        -- Strings
        title,
        status_enum,
        richtext_description,

        -- Numerics

        -- Booleans
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        deleted_at::timestamp_tz as deleted_at,
        created_at::timestamp_tz as created_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats_stream', 'jobs') }}
    where "_meta/op" != 'd'
)

select *
from final
