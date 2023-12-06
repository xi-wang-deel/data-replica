{% snapshot contract_requirements_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'contract_requirement_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select 
    id as contract_requirement_id,
    title,
    country,
    legalstatus as legal_status,
    description,
    type,
    optional as is_optional,
    coalesce(deel_fillable, false) as deel_fillable,
    coalesce(deel_fillable_test_mode_enabled, false) as deel_fillable_test_mode_enabled,
    template,
    state,
    requiredforpayroll as is_required_for_payroll,
    requiredin30days as is_required_in_30_days,
    deletedat as deleted_at,
    is_obsolete,
    exclude_for_global_payroll,
    pages,
    category,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'contractrequirements') }}
where _fivetran_deleted = false

{% endsnapshot %}
