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
)

select
    -- IDs
    prospects.touchpoint_id,
    prospects.prospect_id,
    opportunities.opportunity_id,
    prospects.surrogate_campaign_id,
    prospects.heap_id,
    prospects.touchpoint_source,

    -- Attribution Multipliers
    prospects.first_touch_multiplier as prospect_first_touch_multiplier,
    prospects.last_touch_multiplier as prospect_last_touch_multiplier,
    prospects.fifty_fifty_multiplier as prospect_fifty_fifty_multiplier,
    prospects.position_decay_multiplier as prospect_position_decay_multiplier,
    prospects.even_touch_multiplier as prospect_even_touch_multiplier,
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
    prospects.prospect_created_at,
    prospects.marketing_qualified_at,
    opportunities.opportunity_close_date

from prospects
    left join opportunities on prospects.touchpoint_id = opportunities.touchpoint_id
