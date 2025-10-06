{{config(
    tags = ["revenue"]
)}}

select 1 as val
where 1 = 0
/*
with analytics_l as (
    select
        revenue_stream_id,
        round(sum(revenue_in_usd),2) as al_revenue_in_usd
    from {{ ref('fact_revenues') }}
    group by 1
    order by 1
),

transformation_l as (
    select
        1 as revenue_stream_id,
        round(sum(amount_usd),2) as tl_revenue
    from {{ ref('rev_advance_fee') }}
    group by 1

    union all

    select
        case type
            when 'Deel Inc. - New Card Fee' then 4
            when 'Deel Inc. - Card Delivery Fee' then 2
        end as revenue_stream_id,
        round(sum(amount_usd),2) as tl_revenue
    from {{ ref('rev_deel_cards_fee') }}
    group by 1

    union all

    select
        3 as revenue_stream_id,
        round(sum(amount_usd),2) as tl_revenue
    from {{ ref('rev_deel_cards_interchange') }}
    group by 1

    union all

    select
        6 as revenue_stream_id,
        round(sum(amount_usd),2) as tl_revenue
    from {{ ref('rev_dlocal') }}
    group by 1

    union all

    select
        case revenue_stream_type
            when 'dpa_agreement' then 7
            when 'equipment' then 11
        end as revenue_stream_id,
        round(sum(amount_usd),2) as tl_revenue
    from {{ ref('rev_contractual_rev') }}
    group by 1

    union all

    select
        8 as revenue_stream_id,
        round(sum(amount_usd),2) as tl_revenue
    from {{ ref('rev_early_pay_out') }}
    group by 1

    union all

    select
        9 as revenue_stream_id,
        round(sum(amount_usd),2) as tl_revenue
    from {{ ref('rev_eor_revenues') }}
    group by 1

    union all

    select
        10 as revenue_stream_id,
        round(sum(amount_usd),2) as tl_revenue
    from {{ ref('rev_eor_benefit_service_reports') }}
    group by 1

    union all

    select
        12 as revenue_stream_id,
        round(sum(amount_usd),2) as tl_revenue
    from {{ ref('rev_fx_advance_fee') }}
    group by 1

    union all

    select
        case revenue_type
            when 'deel_card' then 13
            when 'expenditure' then 14
        end as revenue_stream_id,
        round(sum(amount_usd),2) as tl_revenue
    from {{ ref('rev_fx_deel_card') }}
    group by 1

    union all

    select
        15 as revenue_stream_id,
        round(sum(amount_usd),2) as tl_revenue
    from {{ ref('rev_fx_deel_crypto') }}
    group by 1

    union all

    select
        case payment_type
            when 'fx_spread' then 17
            when 'exchange_fixed' then 23
            when 'exchange_variable' then 24
            when 'provider_fixed' then 25
            when 'provider_variable' then 26
        end as revenue_stream_id,
        round(sum(amount_usd),2) as tl_revenue
    from {{ ref('rev_fx_pay_out') }}
    group by 1

    union all

    select
        case provider_type
            when 'Fixed' then 18
            when 'Variable' then 19
        end as revenue_stream_id,
        round(sum(amount_usd),2) as tl_revenue
    from {{ ref('rev_pay_in_provider') }}
    group by 1

    union all

    select
        20 as revenue_stream_id,
        round(sum(amount_usd),2) as tl_revenue
    from {{ ref('rev_payment_fees') }}
    group by 1

    union all

    select
        case payment_method
            when 'payoneer' then 21
            when 'payoneer_bank_transfer' then 22
            when 'pay_pal' then 27
        end as revenue_stream_id,
        round(sum(amount_usd),2) as tl_revenue
    from {{ ref('rev_third_party_transactions') }}
    group by 1

    union all

    select
        iff(is_deel_shield = true or team_id in (28804, 110111, 110113, 110116, 110293, 110447, 112149, 112592), 5, iff(saas_type = 'deel_premium', 34, 28)) as revenue_stream_id,
        round(sum(amount_usd),2) as tl_revenue
    from {{ ref('rev_saas_fees_and_premium') }}
    group by 1

    union all

    select
        iff(is_deel_shield = true or team_id in (28804, 110111, 110113, 110116, 110293, 110447, 112149, 112592), 5, 29) as revenue_stream_id,
        round(sum(amount_usd),2) as tl_revenue
    from {{ ref('rev_service_fees') }}
    group by 1

    union all

    select
        30 as revenue_stream_id,
        round(sum(amount_usd),2) as tl_revenue
    from {{ ref('rev_transferwise_fee') }}
    group by 1

    union all

    select
        31 as revenue_stream_id,
        round(sum(amount_usd),2) as tl_revenue
    from {{ ref('rev_transferwise_revenue') }}
    group by 1
    order by 1
),

transformation_l_final as (
    select
        revenue_stream_id,
        sum(tl_revenue) as tl_revenue
    from transformation_l
    group by 1
)

select
       tl.revenue_stream_id,
       tl.tl_revenue,
       al.al_revenue_in_usd,
       round(tl.tl_revenue - al.al_revenue_in_usd,2) as diff
from transformation_l_final tl
join analytics_l al
    on al.revenue_stream_id = tl.revenue_stream_id
where round(tl.tl_revenue - al.al_revenue_in_usd,2) != 0
*/