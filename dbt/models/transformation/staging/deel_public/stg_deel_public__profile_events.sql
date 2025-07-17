-- stg_deel_public__profile_events.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as profile_event_id,
        profileid as profile_id,
        actorid as actor_id,
        payload['transactionId']::int as transaction_id,
        payload['paymentsTransactionId']::int as payment_transaction_id,
        payload['withdrawalId']::int as withdrawal_id,
        payload['invoiceId']::varchar as invoice_id,

        actortype as actor_type,
        type,
        payload['previous']::varchar as previous_event_value,
        payload['present']::varchar as new_event_value,
        payload['current']::varchar as current_step,
        payload['platform']::varchar as platform,
        payload['device']::varchar as device,
        payload['os']::varchar as operating_system,
        payload['otpProvider']::varchar as otp_provider,
        payload['grantType']::varchar as grant_type,

        get_path(parse_json(payload['deviceDimensions']::varchar), 'height')::number as device_screen_height,
        get_path(parse_json(payload['deviceDimensions']::varchar), 'width')::number as device_screen_width,

        payload['using2FA']::boolean as is_using_2fa,

        createdat as created_at,
        updatedat as updated_at,
        null as deleted_at,
        _fivetran_synced,
        payload
    from {{ source('deel_public', 'profileevents') }}
    where _fivetran_deleted = false
)

select *
from final
