-- monthly_fintech_margin

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['hourly'],
    persist_docs = {'relation': true, 'columns': true}
) }}

with payout as (
    select
        substr(payment_created_at, 0, 7) as month,
        tms_provider_name as provider,
        round(sum(final_withdrawal_amount_usd), 2) as total_volumes_usd,
        round(sum(fintech_revenue_usd), 2) as revenue_usd,
        round(sum(fintech_cost_usd), 2) as cost_usd,
        round(sum(fintech_margin_usd), 2) as margin_usd,
        round(sum(payment_exchange_fixed_revenue_usd), 2) as payment_exchange_fixed_revenue_usd
    from {{ ref('contractor_withdrawals_fintech_margin') }}
    group by 1, 2
),

intercompany as (
    select
        substr(receiver_created_at, 0, 7) as month,
        receiver_provider as provider,
        round(sum(buyer_amount_usd), 2) as total_volumes_usd,
        0 as revenue_usd,
        round(sum(total_costs_usd), 2) as cost_usd,
        -round(sum(total_costs_usd), 2) as margin_usd,
        0 as payment_exchange_fixed_revenue_usd
    from {{ ref('fintech_intercompany_transactions') }}
    where is_wise = 'Yes'
    group by 1, 2
),

unioned as (
    select
        'payout_margin' as type,
        'per_transaction_margin' as sub_type,
        month,
        provider,
        total_volumes_usd,
        revenue_usd,
        cost_usd,
        margin_usd,
        payment_exchange_fixed_revenue_usd
    from payout
    where month is not null

    union all

    select
        'payout_margin' as type,
        'wise_interco_margin' as sub_type,
        month,
        provider,
        total_volumes_usd,
        revenue_usd,
        cost_usd,
        margin_usd,
        payment_exchange_fixed_revenue_usd
    from intercompany
    where month is not null

),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['type','total_volumes_usd','month']) }}
            as monthly_fintech_margin_id,
        -- Strings
        sub_type,
        type,
        provider,
        -- Numerics
        total_volumes_usd,
        revenue_usd,
        cost_usd,
        margin_usd,
        payment_exchange_fixed_revenue_usd,
        -- Booleans

        -- Dates
        month
    -- Timestamps

    -- Semi-structured data
    from unioned
)

select *
from final
