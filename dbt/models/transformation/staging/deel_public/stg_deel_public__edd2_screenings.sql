-- stg_deel_public__edd2_screenings.sql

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
        certificateofgoodstandingfileid as certificate_of_good_standing_file_id,
        tinoreinfileid as tinorein_file_id,
        additionalfileid as additional_file_id,
        bankaccountfileid as bank_account_file_id,
        incorporationdocumentfileid as incorporation_document_file_id,
        governmentidfileid as governmentid_file_id,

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
        _fivetran_synced,
        _fivetran_deleted

    from {{ source('deel_public', 'edd2screenings') }}
    where _fivetran_deleted = false
)

select *
from final

