-- stg_deel_public__cdd1_screenings.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Ids
        id as screening_id,
        profileid as profile_id,
        creatorid as creator_id,
        organization_id,
        rejected_by_id,

        -- Strings
        status,
        companylinkedinprofileurl as company_linkedin_url,
        personallinkedinurl as personal_linkedin_url,
        companywebsiteurl as company_website_url,
        comment,

        -- Timestamps
        createdat as created_at,
        updatedat as updated_at,
        rejected_at,
        _fivetran_synced,
        _fivetran_deleted

    from {{ source('deel_public', 'cdd1screenings') }}
    where _fivetran_deleted = false
)

select *
from final
