{% snapshot employee_bank_info_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'employee_bank_info_id',
    strategy = 'timestamp',
    updated_at = '_fivetran_synced',
  )
}}

select 
    id as employee_bank_info_id,
    employeeid as employee_profile_id,
    payload,
    status,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_public', 'employeebankinfo') }}


{% endsnapshot %}
