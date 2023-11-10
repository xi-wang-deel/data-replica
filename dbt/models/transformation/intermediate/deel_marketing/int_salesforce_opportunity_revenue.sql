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
        opportunities.stage_name,
        sum(line_item_prices.arr_forecast) as opportunity_arr_forecast,
        sum(case
            when opportunities.stage_name = 'Closed Won'
                then line_item_prices.arr_forecast
        end) as closed_won_arr_forecast
    from
        opportunities
        left join line_item_prices
            on opportunities.opportunity_id = line_item_prices.opportunity_id
    group by 1, 2, 3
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
        revenue.organization_id,
        forecasts.opportunity_id,
        forecasts.stage_name,
        forecasts.opportunity_arr_forecast,
        sum(forecasts.closed_won_arr_forecast)
            over (partition by accounts.organization_id) as organization_arr_forecast,
        revenue.revenue_usd,
        forecasts.closed_won_arr_forecast
        / nullif(organization_arr_forecast, 0) as opportunity_share
    from
        opportunity_forecasts as forecasts
        left join accounts
            on forecasts.account_id = accounts.account_id
        left join revenue_by_organization as revenue
            on try_to_numeric(accounts.organization_id) = revenue.organization_id
),

final as (
    select
        opportunity_id,
        opportunity_arr_forecast as total_arr_forecast,
        case
            when stage_name != 'Pre-Qualification'
                then opportunity_arr_forecast
        end as pipeline_arr_generated,
        case
            when stage_name not in ('Closed Won', 'Closed Lost', 'Pre-Qualification')
                then opportunity_arr_forecast
        end as pipeline_arr_open,
        case
            when stage_name = 'Closed Won'
                then opportunity_arr_forecast
        end as closed_won_arr_forecast,
        case
            when stage_name = 'Closed Lost'
                then opportunity_arr_forecast
        end as closed_lost_arr_forecast,
        case
            when stage_name = 'Closed Won'
                then least(
                    coalesce(opportunity_arr_forecast, 0),
                    coalesce(opportunity_share * revenue_usd, 0)
                )
        end as realized_revenue
    from opportunities_organizations
)

select * from final
