
{% snapshot credit_card_snapshot %}

{{ config(
    tags = ['payment_snapshot', 'snapshot'],
    target_schema = 'deel_payment',
    unique_key = 'card_transaction_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}


select 
    id as card_transaction_id,
    card as card_id,
    client as client_id,
    customer as customer_id,
    category as category_id,
    card_number,
    status,
    type,
    amount,
    merchant,
    country,
    currency,
    settlement_amount,
    settlement_currency,
    reference,
    interchange_fee,
    interchange_currency,
    data,
    date as created_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_payments', 'creditcard') }}

{% endsnapshot %}