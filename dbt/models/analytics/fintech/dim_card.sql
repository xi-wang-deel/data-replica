-- dim_card.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'fintech',
    tags = ['fintech', 'hourly']
) }}

with final as (
    select
        card_id,
        card_user_id,
        created_at,
        type,
        external_card_id,
        logo_id,
        is_blocked,
        is_active,
        delivery_address_id
    from {{ ref('stg_deel_cards__cards') }}
)

select *
from final
