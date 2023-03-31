{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["salesforce"]
) }}


with sf_campaigns as (
    select distinct
        surrogate_campaign_id,
        utm_source,
        utm_medium,
        utm_content,
        utm_term,
        utm_campaign
    from {{ ref('stg_salesforce_deel__campaign_members') }}
),

sf_touches as (
    select * from {{ ref('stg_salesforce_deel__campaign_members') }}
),

heap_sessions as (
    select
        {{ dbt_utils.surrogate_key(['utm_source',
                                    'utm_medium',
                                    'utm_content',
                                    'utm_term',
                                    'utm_campaign']) }} as surrogate_campaign_id,
        *
    from {{ ref('base_sessions') }}
),

prospects_base as (
    select * from {{ ref('fact_salesforce_prospects') }}
),

heap_campaigns as (
    select distinct
        surrogate_campaign_id,
        nullif(utm_source, '') as utm_source,
        nullif(utm_medium, '') as utm_medium,
        nullif(utm_content, '') as utm_content,
        nullif(utm_term, '') as utm_term,
        nullif(utm_campaign, '') as utm_campaign
    from heap_sessions
),

campaigns as (
    select * from sf_campaigns
    union
    select * from heap_campaigns
),

prospects as (
    select
        prospect_id,
        heap_id,
        prospect_created_at,
        marketing_qualified_at,
        iff(marketing_qualified_at is not null, 1, 0) as marketing_qualified,
        iff(first_demo_date is not null, 1, 0) as demo_booked,
        iff(sales_working_at is not null, 1, 0) as sales_working
    from prospects_base
),

heap_touchpoints as (
    select
        heap_sessions.surrogate_campaign_id,
        prospects.prospect_id,
        'heap' as touchpoint_source,
        heap_sessions.heap_session_time as touched_at
    from prospects
            join heap_sessions on prospects.heap_id = heap_sessions.heap_user_id
    where datediff('days', heap_sessions.heap_session_time, prospects.prospect_created_at) < 365
),

campaign_touchpoints as (
    select
        surrogate_campaign_id,
        prospect_id,
        'salesforce' as touchpoint_source,
        created_at as touched_at
    from sf_touches
),

unioned as (
    select * from campaign_touchpoints
    union
    select * from heap_touchpoints
),

touchpoints_prospects as (
    select
        unioned.prospect_id,
        prospects.heap_id,
        unioned.surrogate_campaign_id,
        unioned.touchpoint_source,
        prospects.marketing_qualified,
        prospects.demo_booked,
        prospects.sales_working,
        unioned.touched_at,
        prospects.prospect_created_at,
        prospects.marketing_qualified_at
    from unioned
        left join prospects
            using (prospect_id)
    where unioned.touched_at between '2023-01-01 00:00:00' and coalesce(prospects.marketing_qualified_at, current_timestamp)
),

with_rank as (
    select
        *,
        row_number() over (partition by prospect_id order by touched_at) as event_rank_asc,
        row_number() over (partition by prospect_id order by touched_at desc) as event_rank_desc,
        count(surrogate_campaign_id) over (partition by prospect_id) as num_touches
    from touchpoints_prospects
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
        (1.0 / nullif(num_touches, 0)) * event_rank_desc as time_decay_positional_multiplier,
        1.0 / nullif(num_touches, 0) as even_touch_multiplier
    from with_rank
)

select
    -- IDs
    with_attribution.prospect_id,
    with_attribution.surrogate_campaign_id,

    --UTMs / Source
    campaigns.utm_source,
    campaigns.utm_medium,
    campaigns.utm_content,
    campaigns.utm_term,
    campaigns.utm_campaign,
    with_attribution.touchpoint_source,

    -- Attribution multipliers
    with_attribution.first_touch_multiplier,
    with_attribution.last_touch_multiplier,
    with_attribution.fifty_fifty_multiplier,
    with_attribution.time_decay_positional_multiplier,
    with_attribution.even_touch_multiplier,

    -- Conversions
    prospects.marketing_qualified,
    prospects.demo_booked,
    prospects.sales_working,

    -- Milestones
    prospects.prospect_created_at,
    with_attribution.marketing_qualified_at,
    with_attribution.touched_at

from with_attribution
    join campaigns on with_attribution.surrogate_campaign_id = campaigns.surrogate_campaign_id
    join prospects on with_attribution.prospect_id = prospects.prospect_id
