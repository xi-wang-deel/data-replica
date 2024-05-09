-- stg_deel_eor_experience__template_types.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}


with final as (
    select
        -- IDs
        id as template_type_id,
        base_file_google_drive_id,


        -- Strings
        name,
        description,
        review_jira_project_key,
        code

        -- Semi-Structured Data
        -- (Do not include these JSONs for now)
        -- base_file_write_access_groups,
        -- instance_write_access_groups,
        -- instance_comment_access_groups

    from
        {{ source('deel_eor_experience', 'template_types') }}
    where _fivetran_deleted = false

)

select *
from final
