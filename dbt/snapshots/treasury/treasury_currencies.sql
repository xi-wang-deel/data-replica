{% snapshot treasury_currencies_snapshot %}

{{ config(
    tags = ['daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_treasury',
    unique_key = 'currency_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}



-- this snapshot is disabled

select 
    id as currency_id,
    code,
    comment as name,
    type,
    createdat as created_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_treasury', 'currencies') }}

{% endsnapshot %}
