{% snapshot eor_onboarding_steps_snapshot %} -- should this be eor?

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'step_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}


select 
    id as step_id,
    eor_contract_id,
    name,
    lower(status) as status,
    required_for_payroll,
    display_for_employee,
    display_for_client,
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