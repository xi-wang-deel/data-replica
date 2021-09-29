{% snapshot contract_requirements_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'contract_requirement_id',
    strategy = 'timestamp',
    updated_at = '_fivetran_synced',
  )
}}

select 
    id as contract_requirement_id,
    title,
    country,
    legalstatus as legal_status,
    description,
    type,
    optional as is_optional,
    template,
    state,
    requiredforpayroll as is_required_for_payroll,
    requiredin30days as is_required_in_30_days,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_public', 'contractrequirements') }}

{% endsnapshot %}
