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
        id as card_id,
        userid as card_user_id,
        externalid as external_card_id,
        logoid as logo_id,
        issuer,
        name,
        pin,
        active as is_active,
        -- nullif(last4, '----')::int as last_4,
        case when last4 = '----' or last4 = '****' then null
        else last4
        end::int as last_4,
        type,
        blocked as is_blocked,
        expiration as expiration_date,
        terminationdate as termination_date,
        deliveryaddressid as delivery_address_id,
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at,
        _fivetran_deleted,
        _fivetran_synced
    from
        {{ source('deel_cards', 'cards') }} c
    where
        _fivetran_deleted = false
        and deleted_at is null
        and exists (select 1 as v from {{ ref('stg_deel_cards__users') }} cu where cu.card_user_id = c.userid) -- prod
)

select *
from final
