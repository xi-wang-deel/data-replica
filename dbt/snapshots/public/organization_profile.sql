{% snapshot organization_profile_snapshot %}

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'organization_profile_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    id as organization_profile_id,
    profileid as profile_id,
    organizationid as organization_id,
    role,
    department,
    createdat as created_at,
    updatedat as updated_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'organizationprofiles') }}

{% endsnapshot %}
