{% snapshot eor_deposit_accruals_snapshot %}

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'deposit_accrual_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    id as deposit_accrual_id,
    eorcontractid as eor_contract_id,
    totalmonths as total_months,
    monthsleft as months_left,
    status,
    total,
    reference,
    type,
    createdat::timestamp_tz as created_at,
    updatedat::timestamp_tz as updated_at,
    "_meta/op" = 'd' as _fivetran_deleted,
    _record_merged_at::timestamp_tz as _fivetran_synced
from
    {{ source('deel_public_stream', 'depositaccruals') }} 

{% endsnapshot %}
