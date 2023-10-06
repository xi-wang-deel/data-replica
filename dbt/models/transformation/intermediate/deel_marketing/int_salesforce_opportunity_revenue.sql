-- int_salesforce_opportunity_revenue

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['salesforce']
) }}

with line_items as (
    select * from {{ ref('stg_salesforce_deel__opportunity_line_items') }}
),

opportunities as (
    select * from {{ ref('stg_salesforce_deel__opportunities') }}
),

accounts as (
    select * from {{ ref('stg_salesforce_deel__accounts') }}
),

revenue as (
    select * from {{ ref('fact_revenues') }}
),

line_item_prices as (
    select
        opportunity_id,
        line_item_unit_price * line_item_quantity as initial_price,
        case when product_code like 'ESU%' then 1 else 12 end as yearly_multiplier,
        initial_price * yearly_multiplier as arr_forecast
    from line_items
),

opportunity_forecasts as (
    select
        opportunities.opportunity_id,
        opportunities.account_id,
        sum(line_item_prices.arr_forecast) as opportunity_arr_forecast
    from
        opportunities
        left join line_item_prices
            on opportunities.opportunity_id = line_item_prices.opportunity_id
    where opportunities.stage_name = 'Closed Won'
    group by 1, 2
),

revenue_by_organization as (
    select
        organization_id,
        sum(revenue_in_usd) as revenue_usd
    from revenue
    group by 1
),

opportunities_organizations as (
    select
        rbo.organization_id,
        o_f.opportunity_id,
        o_f.opportunity_arr_forecast,
        sum(o_f.opportunity_arr_forecast)
            over (partition by rbo.organization_id) as organization_arr_forecast,
        rbo.revenue_usd,
        o_f.opportunity_arr_forecast / nullif(organization_arr_forecast, 0) as opportunity_share
    from
        opportunity_forecasts o_f
        left join accounts a
            on o_f.account_id = a.account_id
        left join revenue_by_organization rbo
            on try_to_numeric(a.organization_id) = rbo.organization_id


),

final as (
    select
        opportunity_id,
        opportunity_arr_forecast,
        least(
            coalesce(opportunity_arr_forecast, 0),
            coalesce(opportunity_share * revenue_usd, 0)
            ) as opportunity_realized_revenue
    from opportunities_organizations
)

select * from final
