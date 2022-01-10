{% snapshot edd2_screenings_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'screening_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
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
    createdat as created_at,
    updatedat as updated_at,
    certificateofgoodstandingfileid as certificate_of_good_standing_file_id,
    tinoreinfileid as tinorein_file_id,
    additionalfileid as additional_file_id,
    bankaccountfileid as bank_account_file_id,
    incorporationdocumentfileid as incorporation_document_file_id,
    governmentidfileid as governmentid_file_id,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from
    {{ source('deel_public', 'edd2screenings') }}

{% endsnapshot %}