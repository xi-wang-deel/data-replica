{% snapshot edd1_screenings_snapshot %}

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
    companylinkedinprofileurl as company_linkedin_url,
    personallinkedinurl as personal_linkedin_url,
    creatorid as creator_id,
    companywebsiteurl as company_website_url,
    comment,
    createdat as created_at,
    updatedat as updated_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from
    {{ source('deel_public', 'edd1screenings') }}

{% endsnapshot %}