{% snapshot draft_contracts_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'draft_contract_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select
    id as draft_contract_id,
    contract_id,
    organization_id,
    origin['code'] as integration_type,
    data['name'] as draft_name,
    data['type'] as contract_type,
    data,
    created_at,
    updated_at,
    deleted_at,
    
    _fivetran_deleted,
    _fivetran_synced
from 
    {{ source('deel_public', 'draft_contracts') }}

{% endsnapshot %}
