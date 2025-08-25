-- stg_deel_client_payments__auto_billing_configuration_payment_attempts

{{
  config(
    materialized = 'view',
    schema = 'deel_client_payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as payment_attempt_id,

        -- IDs
        auto_billing_configuration_id,
        payment_statement_id,

        -- Strings
        failure_reason,

        -- Numerics

        -- Booleans
        success,

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_client_payments_stream', 'auto_billing_configuration_payment_attempts') }}
    where "_meta/op" != 'd'
)

select *
from final
