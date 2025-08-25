-- stg_deel_cards__cards.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_cards',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as card_id,
        userid as card_user_id,
        externalid as external_card_id,
        logoid as logo_id,
        deliveryaddressid as delivery_address_id,

        -- Strings
        issuer,
        name,
        pin,
        type,
        issuer as card_issuer,

        -- Numerics
        -- nullif(last4, '----')::int as last_4,
        case
            when last4 = '----' or last4 = '****' then null
            else last4
        end::int as last_4,

        -- Booleans
        active as is_active,
        blocked as is_blocked,
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        expiration::timestamp_tz as expiration_date,
        terminationdate::timestamp_tz as termination_date,
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at,
        null::timestamp_tz as deleted_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_cards_stream', 'cards') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
