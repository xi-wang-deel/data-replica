-- stg_deel_public__push_notification_tokens.sql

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
        id as push_notification_token_id,
        user_id,
        device_id,

        -- Strings
        -- Booleans

        -- Timestamps
        expiration_date::date as token_expiration_date,
        created_at as token_created_at,
        updated_at as token_updated_at,
        _fivetran_synced as fivetran_synced_at

    from {{ source('deel_public', 'push_notification_tokens') }}
    where _fivetran_deleted = false  -- excludes deleted tokens

)

select *
from final
