-- stg_deel_ats__job_boards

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
        id as job_board_id,
        -- IDs
        updated_by_hris_organization_user_id,
        created_by_hris_organization_user_id,
        organization_id,
        career_page_setting_id,

        -- Strings
        status_enum,
        type_enum,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at,
        created_at,

        -- Semi-structured data
        settings_json

        -- Other

    from {{ source('deel_ats', 'job_boards') }}
    where _fivetran_deleted = false
)

select *
from final
