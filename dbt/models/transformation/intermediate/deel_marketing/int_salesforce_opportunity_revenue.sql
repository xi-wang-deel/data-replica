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
        iff(opportunities.stage_name like 'Closed%', opportunities.stage_name, 'Open') as pipeline_status,
        sum(line_item_prices.arr_forecast) as opportunity_arr_forecast,
        sum(case when opportunities.stage_name = 'Closed Won'
            then line_item_prices.arr_forecast end) as closed_won_arr_forecast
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
        forecasts.pipeline_status,
        forecasts.opportunity_arr_forecast,
        sum(forecasts.opportunity_arr_forecast)
            over (partition by revenue.organization_id) as organization_arr_forecast,
        revenue.revenue_usd,
        forecasts.closed_won_arr_forecast
            / nullif(forecasts.closed_won_arr_forecast, 0) as opportunity_share
    from
        opportunity_forecasts forecasts
        left join accounts
            on forecasts.account_id = accounts.account_id
        left join revenue_by_organization revenue
            on try_to_numeric(accounts.organization_id) = revenue.organization_id
),

final as (
    select
        opportunity_id,
        opportunity_arr_forecast as total_arr_forecast,
        case when pipeline_status = 'Open'
            then opportunity_arr_forecast
        end as open_pipeline,
        case when pipeline_status = 'Closed Won'
            then opportunity_arr_forecast
        end as closed_won_arr_forecast,
        case when pipeline_status = 'Closed Lost'
            then opportunity_arr_forecast
        end as closed_lost_arr_forecast,
        case when pipeline_status = 'Closed Won'
            then least(
                coalesce(opportunity_arr_forecast, 0),
                coalesce(opportunity_share * revenue_usd, 0)
            ) end as realized_revenue
    from opportunities_organizations
)

select * from final
