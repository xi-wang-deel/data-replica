{% snapshot employee_onboarding_steps_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'onboarding_step_id',
    strategy = 'timestamp',
    updated_at = '_fivetran_synced',
  )
}}

select 
    id as onboarding_step_id,
    eor_contract_id,
    name,
    lower(status) as status,
    required_for_payroll as is_required_for_payroll,
    display_for_employee as is_display_for_employee,
    display_for_client as is_display_for_client,
    context,
    created_at,
    updated_at,
    deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_public', 'employee_onboarding_steps') }}

{% endsnapshot %}

