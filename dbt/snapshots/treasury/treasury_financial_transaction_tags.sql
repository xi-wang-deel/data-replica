{% snapshot treasury_financial_transaction_tags_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_treasury',
    unique_key = 'financial_transaction_tag_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select 
    id as financial_transaction_tag_id,
    tagid as tag_id,
    financialtransactionid as financial_transaction_id,

    cast(null as timestamptz) as deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('deel_treasury', 'financialtransactiontags') }}

{% endsnapshot %}