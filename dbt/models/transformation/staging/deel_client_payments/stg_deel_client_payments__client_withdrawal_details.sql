-- stg_deel_client_payments__client_withdrawal_details.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_client_payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- ids
        id as client_withdrawal_detail_id,
        withdrawal_id,

        -- strings
        withdrawal_type,
        provider_fee_currency,

        -- numerics
        provider_fee,
        exchange_rate,
        exchange_fee,

        -- booleans

        -- dates

        -- timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        deleted_at


        -- semi-structured data
    from {{ source('deel_client_payments_stream', 'client_withdrawal_details') }}
    where "_meta/op" != 'd'
)

select *
from final
