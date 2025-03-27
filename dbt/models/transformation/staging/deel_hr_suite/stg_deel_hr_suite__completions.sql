-- stg_deel_hr_suite__completions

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
        id as completion_id,

        -- IDs
        completable_id,
        completion_by_hris_organization_user_id,
        forced_completion_by_hris_organization_user_id,

        -- Strings
        completable_type_slug,

        -- Numerics
        percentage,

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at,
        created_at,
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'completions') }}
    where _fivetran_deleted = false
)

select *
from final
