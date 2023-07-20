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

opportunity_prices as (
    select
        opportunities.opportunity_id,
        opportunities.account_id,
        sum(iff(line_items.line_item_unit_price > 0,
                line_items.line_item_quantity * line_items.line_item_unit_price,
                1.0)) as total_price_opportunity
    from
        opportunities
        left join line_items
            on opportunities.opportunity_id = line_items.opportunity_id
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
        revenue_by_organization.organization_id,
        opportunity_prices.opportunity_id,
        opportunity_prices.total_price_opportunity,
        sum(opportunity_prices.total_price_opportunity)
            over (partition by revenue_by_organization.organization_id) as total_price_organization,
        revenue_by_organization.revenue_usd
    from
        revenue_by_organization
        join accounts
            on revenue_by_organization.organization_id = try_to_numeric(accounts.organization_id)
        join opportunity_prices
            on accounts.account_id = opportunity_prices.account_id
),

final as (
    select
        *,
        total_price_opportunity / total_price_organization as opportunity_share,
        opportunity_share * revenue_usd as opportunity_revenue_usd
    from opportunities_organizations
)

select * from final
