{% snapshot eor_payslip_approvals_snapshot %}

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = "payslip_id || ' - ' || approver_user_id",
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

select 
    payslipid as payslip_id,
    approverid as approver_user_id,
    createdat as created_at,
    null as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from 
    {{ source('deel_public', 'payslipapprovals') }}

where _fivetran_deleted = false

{% endsnapshot %}
