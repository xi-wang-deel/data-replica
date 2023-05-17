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
        heap_id,
        lead_source,
        lead_source_type,
        lead_source_details,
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
        prospects.heap_id,
        prospects.lead_source,
        prospects.lead_source_type,
        prospects.lead_source_details,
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

with_attribution as (
    select
        *,
        iff(event_rank_asc = 1, 1.0, 0.0) as first_touch_multiplier,
        iff(event_rank_desc = 1, 1.0, 0.0) as last_touch_multiplier,
        case when num_touches = 1 then 1.0
            when event_rank_asc = 1 or event_rank_desc = 1 then 0.5
            else 0.0
        end as fifty_fifty_multiplier,
        1.0 * event_rank_asc / sum(event_rank_asc) over (partition by prospect_id) as position_decay_multiplier,
        1.0 / nullif(num_touches, 0) as even_touch_multiplier,
        case when num_touches = 1 then 1.0
            when num_touches = 2 then 0.5
            when event_rank_asc = 1 or event_rank_desc = 1 then 0.4
            else 0.2 / (num_touches - 2)
        end as positional_multiplier
    from with_categories
),

with_attribution_unweighted_extras as (
    select
        *,
        case when event_rank_asc = 1 or event_rank_desc = 1
            then position_decay_multiplier * 1.2
            else position_decay_multiplier
        end as unweighted_position_decay_first_last_boost_multiplier,
        case when touchpoint_source = 'salesforce'
            then position_decay_multiplier * 1.2
            else position_decay_multiplier
        end as unweighted_position_decay_sf_boost_multiplier,
        case when event_rank_asc = 1
            then position_decay_multiplier * 1.5
            else position_decay_multiplier
        end as unweighted_position_decay_first_boost_multiplier,
        case when touchpoint_source = 'salesforce'
            then positional_multiplier * 1.2
            else positional_multiplier
        end as unweighted_positional_sf_boost_multiplier
    from with_attribution
),

with_attribution_weighted_extras as (
    select
        *,
        unweighted_position_decay_first_last_boost_multiplier
            / sum(unweighted_position_decay_first_last_boost_multiplier)
            over (partition by prospect_id) as weighted_position_decay_first_last_boost_multiplier,
        unweighted_position_decay_sf_boost_multiplier
            / sum(unweighted_position_decay_sf_boost_multiplier)
            over (partition by prospect_id) as weighted_position_decay_sf_boost_multiplier,
        unweighted_position_decay_first_boost_multiplier
            / sum(unweighted_position_decay_first_boost_multiplier)
            over (partition by prospect_id) as weighted_position_decay_first_boost_multiplier,
        unweighted_positional_sf_boost_multiplier
            / sum(unweighted_positional_sf_boost_multiplier)
            over (partition by prospect_id) as weighted_positional_sf_boost_multiplier
    from with_attribution_unweighted_extras
)

select
    -- IDs
    touchpoint_id,
    prospect_id,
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
    days_since_last_touch,

    -- Attribution multipliers
    first_touch_multiplier,
    last_touch_multiplier,
    fifty_fifty_multiplier,
    position_decay_multiplier,
    even_touch_multiplier,
    weighted_position_decay_first_last_boost_multiplier,
    weighted_position_decay_sf_boost_multiplier,
    weighted_position_decay_first_boost_multiplier,
    weighted_positional_sf_boost_multiplier,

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

from with_attribution_weighted_extras
