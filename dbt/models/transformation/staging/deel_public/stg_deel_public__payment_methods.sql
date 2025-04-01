-- stg_deel_public__payment_methods.sql

{{
  config(
    materialized = 'table',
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
        {{ payment_method_mapping('payment_method') }} as payment_method_type,
        payload['status']::varchar as verification_status,
        iff(payload:country::text rlike '^[A-Z]{2,3}$', payload:country::text, null) as issuer_country_code, /*distinct 2- or 3-letter uppercase country codes filtering out invalid values*/
        payload:brand::text as card_brand,
        payload:funding::text as card_funding_type,
        payload['currency']::varchar as issuer_currency,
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
