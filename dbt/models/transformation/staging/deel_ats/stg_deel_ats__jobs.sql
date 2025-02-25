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
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        deleted_at,
        created_at,
        _fivetran_synced,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats', 'jobs') }}
    where _fivetran_deleted = false
)

select *
from final
