{% snapshot shield_approvals_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'shield_approval_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select
    id as shield_approval_id,
    contract_id,
    type,
    is_active,
    contract_name,
    job_title,
    contract_scope,
    additional_documents,
    seniority_level,
    special_clauses,
    notice_period,
    created_at,
    updated_at,
    null as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'shield_approvals') }}

{% endsnapshot %}
