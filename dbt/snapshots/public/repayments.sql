{% snapshot repayments_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'repayment_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select
    id as repayment_id,
    advanceid as advance_id,
    lefttopay as left_to_pay,
    rates as currency_rates,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_public', 'repayments') }}

{% endsnapshot %}