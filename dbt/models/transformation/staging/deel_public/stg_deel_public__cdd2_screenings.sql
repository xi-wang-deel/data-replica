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

        -- Booleans
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Timestamps
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at,
        rejected_at::timestamp_tz as rejected_at,
        flow_published_at::timestamp_tz as _fivetran_synced

    from {{ source('deel_public_stream', 'cdd2screenings') }}
    where "_meta/op" != 'd'
)

select *
from final
