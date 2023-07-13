{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'fintech',
    tags = ['hourly', 'fintech']
) }}

with final as (
    select
        cb.card_balance_id,
        cu.contractor_id,
        cb.balance,
        cb.holder,
        cb.created_at
    from
        {{ ref('stg_deel_cards__balances') }} cb
        join {{ ref('stg_deel_cards__users') }} cu
            on cu.card_user_id = cb.card_user_id
)

select *
from final
