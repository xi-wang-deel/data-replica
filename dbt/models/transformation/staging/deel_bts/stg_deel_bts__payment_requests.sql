-- stg_deel_bts__payment_requests.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_bts',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as bts_request_id,
        uuid,
        currency as bts_currency,
        status as bts_status,
        purpose as bts_purpose,
        amount::number as bts_amount,
        created_at::timestamp_tz as bts_request_created_at,
        updated_at::timestamp_tz as bts_request_updated_at,
        parse_json(data) as data
    from
        {{ source('deel_bts_stream', 'paymentrequests') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
