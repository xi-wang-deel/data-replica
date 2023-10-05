{% snapshot employee_bank_info_snapshot %}

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'employee_bank_info_id',
    strategy = 'check',
    check_cols = 'all',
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
    _fivetran_synced
from
    {{ source('deel_public', 'employeebankinfo') }}


{% endsnapshot %}
