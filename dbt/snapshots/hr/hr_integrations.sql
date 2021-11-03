{% snapshot hr_integrations_snapshot %}

{{ config(
    tags = ['hr_snapshot', 'snapshot'],
    target_schema = 'deel_hr',
    unique_key = 'hr_integration_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select
    id as hr_integration_id,
    serviceid as service_id,
    lower(type) as type,
    lower(status) as status,
    -- reference, -- Removed from PG
    auth,
    settings,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('deel_hr', 'integrations') }}
where 
    ServiceId = 34  -- prod

{% endsnapshot %}
