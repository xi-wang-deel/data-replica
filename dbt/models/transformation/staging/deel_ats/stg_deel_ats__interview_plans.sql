-- stg_deel_ats__interview_plans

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
        id as interview_plans_id,

        -- IDs
        organization_id,

        -- Strings
        richtext_description,
        title,
        status_enum,

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced,
        created_at,
        deleted_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats', 'interview_plans') }}
    where _fivetran_deleted = false
)

select *
from final
