{% snapshot eor_terminations_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'termination_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    id as termination_id,
    end_date,
    severance_state,
    legal_fee_amount,
    type as termination_type,
    pto_state,
    tags,
    final_invoice_type,
    ex_assignee_id,
    severance_amount,
    client_desired_end_date,
    pto_amount,
    eor_contract_id,
    legal_fee_state,
    requester_id,
    status,
    created_at,
    updated_at,
    deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'eor_terminations') }}

{% endsnapshot %}