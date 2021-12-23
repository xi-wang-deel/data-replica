{% snapshot treasury_currencies_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_treasury',
    unique_key = 'currency_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select 
    id as currency_id,
    code,
    comment as name,

    createdat as created_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('deel_treasury', 'currencies') }}

{% endsnapshot %}