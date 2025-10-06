{% snapshot cdd1_screenings_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'screening_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false,
  )
}}

-- this snapshot is disabled

select
    id as screening_id,
    profileid as profile_id,
    status,
    companylinkedinprofileurl as company_linkedin_url,
    personallinkedinurl as personal_linkedin_url,
    creatorid as creator_id,
    companywebsiteurl as company_website_url,
    comment,
    createdat as created_at,
    updatedat as updated_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'cdd1screenings') }}

{% endsnapshot %}
