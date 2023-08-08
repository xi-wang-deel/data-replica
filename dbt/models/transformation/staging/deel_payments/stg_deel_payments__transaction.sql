-- stg_deel_payments__transaction.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as payment_transaction_id,
        provider,
        provider_ref,
        type,
        account,
        amount,
        currency,
        description,
        data,
        created_at
    from
        {{ source('deel_payments', 'transaction') }}
    where
        _fivetran_deleted = false
)

select *
from final
