{% snapshot organization_profile_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'organization_profile_id',
    strategy = 'timestamp',
    updated_at = '_fivetran_synced',
  )
}}

select
    id organization_profile_id,
    profileid as profile_id,
    organizationid as organization_id,
    role,

    createdat as created_at,
    updatedat as updated_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from {{ source('deel_public', 'organizationprofiles') }}

{% endsnapshot %}