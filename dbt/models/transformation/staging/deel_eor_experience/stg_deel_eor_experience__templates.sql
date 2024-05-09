-- stg_deel_eor_experience__templates.sql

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
        id as template_id,
        type_id,
        origin_template_id,
        legal_owner_profile_id,
        organization_id,
        review_jira_ticket_id,
        google_drive_file_id,
        secondary_language_locale_id,

        -- Strings
        country_code,
        prefix,
        name,
        suffix,
        region_code,
        status,
        contract_type,

        -- Timestamps
        created_at,
        updated_at
    from
        {{ source('deel_eor_experience', 'templates') }}
    where _fivetran_deleted = false

)

select *
from final
