{% snapshot contract_files_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = "contract_id || ' - ' || contract_requirement_id",
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select 
    contractid as contract_id,
    contractrequirementid as contract_requirement_id,
    ownerid as owner_profile_id,
    filename,
    createdat as created_at,
    updatedat as updated_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'contractfiles') }}

{% endsnapshot %}
