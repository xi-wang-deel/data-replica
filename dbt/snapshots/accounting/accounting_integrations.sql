{% snapshot accounting_integrations_snapshot %}

{{ config(
    tags = ['accounting_snapshot', 'snapshot'],
    target_schema = 'deel_accounting',
    unique_key = 'accounting_integration_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select 
    id as accounting_integration_id,
    serviceid as service_id,
    lower(type) as type,
    lower(status) as status,
    reference,
    accesstoken as access_token,
    expiredat as expired_at,
    refreshtoken as refresh_token,
    refreshexpiredat as refresh_expired_at,
    data,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_accounting', 'integrations') }}
where 
    ServiceId = 34  -- prod

{% endsnapshot %}
