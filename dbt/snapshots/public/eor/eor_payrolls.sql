{% snapshot eor_payrolls_snapshot %}

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'payroll_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select 
    id as payroll_id,
    eorcontractid as eor_contract_id,
    paymentcycleid as payment_cycle_id,
    status,
    "START" as start_at,
    lock,
    end as ends_at,
    netpayment as net_payment,
    modifieruserid as amendment_user_id,
    amended as is_amended,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from 
    {{ source('deel_public', 'payrolls') }}

{% endsnapshot %}
