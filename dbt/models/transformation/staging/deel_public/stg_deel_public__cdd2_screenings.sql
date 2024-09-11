-- stg_deel_public__cdd2_screenings.sql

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
        organization_id,
        legal_entity_id,
        rejected_by_id,

        -- Strings
        status,
        active as is_active,
        fullname as full_name,
        linkedinprofileurl as linkedin_url,
        clientcontractorrelationship as client_contractor_relationship,
        websiteurl as website_url,
        operationtype as operation_type,
        comment,

        -- Timestamps
        createdat as created_at,
        updatedat as updated_at,
        rejected_at,
        _fivetran_synced,
        _fivetran_deleted

    from {{ source('deel_public', 'cdd2screenings') }}
    where _fivetran_deleted = false
)

select *
from final
