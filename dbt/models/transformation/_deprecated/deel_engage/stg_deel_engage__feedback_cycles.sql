-- stg_deel_engage__feedback_cycles.sql

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'feedback_cycle_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        -- ids
        id as feedback_cycle_id,
        company_id,
        created_by_company_user_id,
        duplicated_from_id,
        versioned_feedback_cycle_id,
        recent_editor_company_user_id,
        published_by_company_user_id,

        -- strings
        title as feedback_cycle_title,
        description as feedback_cycle_description,

        -- numerics
        repetition_frequency,

        -- timestamps
        starts_at,
        published_at,
        created_at,
        updated_at,
        _fivetran_synced

    from {{ source('zavvy_public', 'feedback_cycles') }}
    where
        _fivetran_deleted = false
)

select *
from final
