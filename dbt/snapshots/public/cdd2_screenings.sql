{% snapshot cdd2_screenings_snapshot %} --noqa

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'screening_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    id as screening_id,
    profileid as profile_id,
    status,
    active as is_active,
    fullname as full_name,
    linkedinprofileurl as linkedin_url,
    clientcontractorrelationship as client_contractor_relationship,
    websiteurl as website_url,
    operationtype as operation_type,
    comment,
    createdat::timestamp_tz as created_at,
    updatedat::timestamp_tz as updated_at,
    -- certificateofgoodstandingfileid as certificate_of_good_standing_file_id,
    -- tinoreinfileid as tinorein_file_id,
    -- additionalfileid as additional_file_id,
    -- bankaccountfileid as bank_account_file_id,
    -- incorporationdocumentfileid as incorporation_document_file_id,
    -- governmentidfileid as governmentid_file_id,
    "_meta/op" = 'd' as _fivetran_deleted,
    flow_published_at::timestamp_tz as _fivetran_synced
from
    {{ source('deel_public_stream', 'cdd2screenings') }}

{% endsnapshot %}