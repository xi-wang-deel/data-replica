-- dim_card.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_cards',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        c.card_id,
        c.card_user_id,
        c.external_card_id,
        c.delivery_address_id,
        c.logo_id,

        -- Strings
        c.type,
        c.card_issuer,

        -- Numerics
        c.num_approved_transactions,

        -- Booleans
        c.is_blocked,
        c.is_active,

        -- Dates

        -- Timestamps
        c.created_at

        -- Semi-structured data

    from
        {{ ref('int_deel_card_cards') }} as c
)

select *
from final
