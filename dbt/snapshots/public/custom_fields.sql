{% snapshot custom_fields_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'custom_field_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- snapshot is disabled

select
    id as custom_field_id,
    teamid as team_id,
    name as name,
    type as type,
    organizationid as organization_id,
    "VALUES" as filed_values,
    createdat as created_at,
    updatedat as updated_at,
    _fivetran_deleted,
    _fivetran_synced
from
     {{ source('deel_public', 'customfields') }}

{% endsnapshot %}
