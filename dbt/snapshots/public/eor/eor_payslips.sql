{% snapshot eor_payslips_snapshot %}

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'payslip_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select 
    id as payslip_id,
    eorcontractid as eor_contract_id,
    employeeid as employee_profile_id,
    "FROM" as from_date,
    "TO" as to_date,
    file as filename,
    lower(status) as status,
    rejectedbyid as rejected_by_user_id,
    rejectedat as rejected_at,
    rejectreason as rejected_reason,
    uploaderid as uploader_user_id,
    uploadedat as uploaded_at,
    published_by,
    published_at,
    global_payroll_details_id,
    global_payroll_contract_id,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from 
    {{ source('deel_public', 'payslips') }}

{% endsnapshot %}
