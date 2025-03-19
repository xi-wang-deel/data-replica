-- stg_deel_hr_suite__feedbacks

{{
  config(
    materialized = 'view',
    schema = 'deel_hr_suite',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as feedback_id,

        -- IDs
        shared_by_hris_organization_user_id,
        form_id,
        reviewee_hris_organization_user_id,
        approved_by_hris_organization_user_id,
        review_cycle_id,
        review_cycle_feedback_type_id,
        reviewer_hris_organization_user_id,
        created_by_hris_organization_user_id,

        -- Strings
        type_slug,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced,
        submitted_at,
        rejected_by_reviewer_hris_organization_user_at,
        created_at,
        updated_at,
        shared_at,
        approved_at,
        approved_by_reviewer_hris_organization_user_at,
        rejected_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'feedbacks') }}
    where _fivetran_deleted = false
)

select *
from final
