-- fact_cards_balances.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'fintech',
    tags = ['hourly', 'fintech']
) }}

with final as (
    select
        -- IDs
        cb.card_balance_id,
        cu.contractor_id,

        -- Strings
        cb.holder,

        -- Numerics
        cb.balance,

        -- Booleans

        -- Dates

        -- Timestamps
        cb.created_at

        -- Semi-structured data

    from
        {{ ref('stg_deel_cards__balances') }} as cb
        inner join {{ ref('stg_deel_cards__users') }} as cu
            on cb.card_user_id = cu.card_user_id
)

select *
from final
