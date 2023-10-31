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

        -- Numerics
        -- nullif(last4, '----')::int as last_4,
        case
            when last4 = '----' or last4 = '****' then null
            else last4
        end::int as last_4,

        -- Booleans
        active as is_active,
        blocked as is_blocked,
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        expiration as expiration_date,
        terminationdate as termination_date,
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at,
        _fivetran_synced

        -- Semi-structured data

    from
        {{ source('deel_cards', 'cards') }} as c
    where
        _fivetran_deleted = false
        and deleted_at is null
        and exists (select 1 as v from {{ ref('stg_deel_cards__users') }} as cu where cu.card_user_id = c.userid) -- prod
)

select *
from final
