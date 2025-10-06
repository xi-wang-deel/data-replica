{% snapshot repayments_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'repayment_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false,
  )
}}

-- this snapshot is disabled

select
    id as repayment_id,
    advanceid as advance_id,
    advance_external_repayment_id,
    lefttopay as left_to_pay,
    rates as currency_rates,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'repayments') }}

{% endsnapshot %}
