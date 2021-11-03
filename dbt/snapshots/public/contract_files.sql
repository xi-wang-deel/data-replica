{% snapshot contract_files_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = "contract_id || ' - ' || contract_requirement_id",
    strategy = 'timestamp',
    updated_at = '_fivetran_synced',
  )
}}

select 
    ContractId as contract_id,
    ContractRequirementId as contract_requirement_id,
    OwnerId as owner_profile_id,
    filename,
    createdAt as created_at,
    updatedAt as updated_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('deel_public', 'contractfiles') }}

{% endsnapshot %}
