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
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at,
        rejected_at::timestamp_tz as rejected_at,
        flow_published_at::timestamp_tz as _fivetran_synced,
        "_meta/op" = 'd' as _fivetran_deleted

    from {{ source('deel_public_stream', 'cdd1screenings') }}
    where "_meta/op" != 'd'
)

select *
from final
