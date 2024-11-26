-- stg_deel_engage__feedbacks.sql

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'feedback_id',
    tags = ['daily', 'engage']
  )
}}

with final as (
    select
        -- ids
        id as feedback_id,
        reviewee_company_user_id,
        reviewer_company_user_id,
        created_by_company_user_id,
        form_id,
        feedback_cycle_id,
        approved_by_company_user_id,
        feedback_cycle_feedback_type_id,
        shared_by_company_user_id,

        -- strings
        -- converting camelCase to snake_case
        lower(regexp_replace(type, '([a-z])([A-Z])', '\\1_\\2')) as feedback_type,

        -- timestamps
        submitted_at,
        shared_at,
        approved_at,
        created_at,
        updated_at,
        rejected_at,
        approved_by_reviewer_company_user_at,
        rejected_by_reviewer_company_user_at,
        _fivetran_synced

    from {{ source('zavvy_public', 'feedbacks') }}
    where
        _fivetran_deleted = false
)

select *
from final
