{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["salesforce"]
) }}

with prospects as (
    select * from {{ ref('int_salesforce_prospects_attribution') }}
),

opportunities as (
    select * from {{ ref('int_salesforce_opportunities_attribution') }}
),

opportunities_by_touchpoint as (
    select
        touchpoint_id,
        count(distinct opportunity_id) as num_opportunities,
        iff(num_opportunities = 0, 1, num_opportunities) as num_opportunities_divider
    from opportunities
    group by 1
)

select
    -- IDs
    prospects.touchpoint_id,
    prospects.prospect_id,
    opportunities.opportunity_id,
    prospects.surrogate_campaign_id,
    prospects.heap_id,
    prospects.sf_campaign_id,

    -- Sources
    prospects.lead_source,
    prospects.lead_source_type,
    prospects.lead_source_details,
    prospects.touchpoint_source,

    -- Other touchpoint info
    prospects.sf_campaign_name,
    prospects.touchpoint_category,
    prospects.days_since_last_touch,

    -- Attribution Multipliers
    1.0 * prospects.first_touch_multiplier
        / opportunities_by_touchpoint.num_opportunities_divider as prospect_first_touch_multiplier,
    1.0 * prospects.last_touch_multiplier
        / opportunities_by_touchpoint.num_opportunities_divider as prospect_last_touch_multiplier,
    1.0 * prospects.fifty_fifty_multiplier
        / opportunities_by_touchpoint.num_opportunities_divider as prospect_fifty_fifty_multiplier,
    1.0 * prospects.position_decay_multiplier
        / opportunities_by_touchpoint.num_opportunities_divider as prospect_position_decay_multiplier,
    1.0 * prospects.even_touch_multiplier
        / opportunities_by_touchpoint.num_opportunities_divider as prospect_even_touch_multiplier,
    1.0 * prospects.weighted_position_decay_first_last_boost_multiplier
        / opportunities_by_touchpoint.num_opportunities_divider as prospect_weighted_position_decay_first_last_boost_multiplier,
    1.0 * prospects.weighted_position_decay_sf_boost_multiplier
        / opportunities_by_touchpoint.num_opportunities_divider as prospect_weighted_position_decay_sf_boost_multiplier,
    1.0 * prospects.weighted_position_decay_first_boost_multiplier
        / opportunities_by_touchpoint.num_opportunities_divider as prospect_weighted_position_decay_first_boost_multiplier,
    1.0 * prospects.weighted_positional_sf_boost_multiplier
        / opportunities_by_touchpoint.num_opportunities_divider as prospect_weighted_positional_sf_boost_multiplier,
    opportunities.first_touch_multiplier as opportunity_first_touch_multiplier,
    opportunities.last_touch_multiplier as opportunity_last_touch_multiplier,
    opportunities.fifty_fifty_multiplier as opportunity_fifty_fifty_multiplier,
    opportunities.position_decay_multiplier as opportunity_position_decay_multiplier,
    opportunities.even_touch_multiplier as opportunity_even_touch_multiplier,

    -- Conversions
    prospects.marketing_qualified,
    prospects.demo_booked,
    prospects.sales_working,
    opportunities.sales_qualified,
    opportunities.closed_won,

    -- Timestamps
    prospects.touched_at,
    prospects.prospect_created_at,
    prospects.marketing_qualified_at,
    prospects.sales_working_at,
    prospects.first_demo_date,
    opportunities.sales_qualified_date,
    opportunities.opportunity_close_date

from prospects
    left join opportunities
        on prospects.touchpoint_id = opportunities.touchpoint_id
    left join opportunities_by_touchpoint
        on prospects.touchpoint_id = opportunities_by_touchpoint.touchpoint_id
