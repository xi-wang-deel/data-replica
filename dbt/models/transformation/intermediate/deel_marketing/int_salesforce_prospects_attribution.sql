{{ config(
    schema = "marketing",
    materialized = "view",
    tags = ["salesforce"]
) }}

with prospects_base as (
    select * from {{ ref('salesforce_prospects') }}
),

prospects as (
    select
        prospect_id,
        lead_id,
        contact_id,
        heap_id,
        lead_source,
        lead_source_type,
        lead_source_details,
        country_name,
        prospect_created_at,
        marketing_qualified_at,
        sales_working_at,
        first_demo_date,
        iff(marketing_qualified_at is not null, 1, 0) as marketing_qualified,
        iff(first_demo_date is not null, 1, 0) as demo_booked,
        iff(sales_working_at is not null, 1, 0) as sales_working
    from prospects_base
),

touchpoints as (
    select * from {{ ref('int_attribution_touchpoints') }}
),

touchpoints_prospects as (
    select
        {{ dbt_utils.star(ref('int_attribution_touchpoints')) }},
        prospects.lead_id,
        prospects.heap_id,
        prospects.lead_source,
        prospects.lead_source_type,
        prospects.lead_source_details,
        prospects.country_name,
        prospects.marketing_qualified,
        prospects.demo_booked,
        prospects.sales_working,
        prospects.prospect_created_at,
        prospects.marketing_qualified_at,
        prospects.sales_working_at,
        prospects.first_demo_date
    from touchpoints
        left join prospects
            using (prospect_id)
    where
        touchpoints.touched_at > dateadd('days', -90, prospects.prospect_created_at)
        and touchpoints.touched_at < dateadd('hour',
                                             1,
                                             coalesce(prospects.marketing_qualified_at,
                                                      prospects.sales_working_at,
                                                      current_timestamp))
),

with_rank as (
    select
        *,
        row_number() over (partition by prospect_id order by touched_at) as event_rank_asc,
        row_number() over (partition by prospect_id order by touched_at desc) as event_rank_desc,
        count(sf_campaign_type) over (partition by prospect_id
                                   order by touched_at
                                   rows between unbounded preceding and current row) as conversion_rank,
        count(surrogate_campaign_id) over (partition by prospect_id) as num_touches
    from touchpoints_prospects
),

with_categories as (
    select
        *,
        case
            when num_touches = 1 and touchpoint_source = 'heap' then 'Only Touch - Heap'
            when num_touches = 1 and touchpoint_source = 'salesforce' then 'Only Touch - SF'
            when event_rank_asc = 1 then 'Awareness'
            when sf_campaign_type = 'Demo Signup / Trial' then 'Conversion Touch'
            when sf_campaign_type is not null then 'Consideration Touch'
            when days_since_last_touch >= 7 then 'Reactivation'
            when conversion_rank > 0 then 'Consideration Session'
            else 'Engagement Session'
        end as touchpoint_category
    from with_rank
),

with_first_touch_boost as (
    select
        *,
        sum(event_rank_asc) over (partition by prospect_id) as total_rank,
        case when event_rank_asc = 1 then 2
            else event_rank_asc
        end as unweighted_position_decay
    from with_categories
),

with_attribution as (
    select
        *,
        case when num_touches = 1 then 1.0
            when event_rank_asc = 1 or event_rank_desc = 1 then 0.5
            else 0.0
        end as fifty_fifty_multiplier,
        1.0 * unweighted_position_decay / (total_rank + 1) as weighted_position_decay_multiplier
    from with_first_touch_boost
)

select
    -- IDs
    touchpoint_id,
    prospect_id,
    lead_id,
    contact_id,
    surrogate_campaign_id,
    sf_campaign_id,
    heap_id,

    -- Sources
    lead_source,
    lead_source_type,
    lead_source_details,
    touchpoint_source,

    -- Other touchpoint info
    sf_campaign_name,
    touchpoint_category,
    country_name,
    days_since_last_touch,

    -- Attribution multipliers
    fifty_fifty_multiplier,
    weighted_position_decay_multiplier,

    -- Conversions
    marketing_qualified,
    demo_booked,
    sales_working,

    -- Milestones
    touched_at,
    prospect_created_at,
    marketing_qualified_at,
    sales_working_at,
    first_demo_date

from with_attribution
