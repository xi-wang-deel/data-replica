{% snapshot treasury_financial_transaction_tags_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_treasury',
    unique_key = 'financial_transaction_tag_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select 
    id as financial_transaction_tag_id,
    tagid as tag_id,
    financialtransactionid as financial_transaction_id,

    cast(null as timestamptz) as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_treasury', 'financialtransactiontags') }}

{% endsnapshot %}