-- stg_deel_public__payment_methods.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as method_id,
        user_id as profile_id,
        organization_id,

        -- Strings
        payment_method,
        case when payment_method in (
            'stripe_ach',
            'stripe_card',
            'stripe_sepa_debit',
            'brex',
            'go_cardless',
            'stripe_bacs_debit',
            'go_cardless_becs',
            'bt_card',
            'adyen_card',
            'alviere_ach'
        ) then 'pull'
        when payment_method in (
            'bank_transfer',
            'transferwise',
            'mercury_wire',
            'coinbase',
            'pay_pal',
            'bt_pay_pal'
        ) then 'push' end as payment_method_type,
        payload['status']::varchar as verification_status,

        -- Numerics
        verify_attempts,

        -- Booleans
        is_active,
        is_default,
        is_cross_border,
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        refreshed_at,
        created_at,
        updated_at,
        null::timestamp_tz as deleted_at,
        _fivetran_synced,

        -- Semi-structured data
        payload
    from {{ source('deel_public', 'paymentmethods') }}
    where _fivetran_deleted = false
)

select *
from final
