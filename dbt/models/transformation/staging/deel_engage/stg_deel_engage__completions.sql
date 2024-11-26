-- stg_deel_engage__completions

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'completion_id',
    tags = ['daily', 'engage']
  )
}}

with final as (
    select
        -- ids
        id as completion_id,
        completable_id,
        user_id,
        journey_repetition_id,
        assignment_id,
        force_completed_by_company_user_id,

        -- strings
        -- converting camelCase to snake_case
        lower(regexp_replace(completable_type, '([a-z])([A-Z])', '\\1_\\2')) as completable_type,

        -- numerics
        percentage,

        -- timestamps
        created_at,
        updated_at,
        _fivetran_synced

    from {{ source('zavvy_public', 'completions') }}
    where
        _fivetran_deleted = false
)

select *
from final
