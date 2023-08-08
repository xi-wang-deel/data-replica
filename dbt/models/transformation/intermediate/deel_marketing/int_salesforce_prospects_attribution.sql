-- int_salesforce_prospects_attribution.sql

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
        prospect_country_name,
        prospect_company_size,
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
        {{ dbt_utils.star(ref('int_attribution_touchpoints'), relation_alias='touchpoints') }},
        coalesce(prospects_contacts.prospect_id, prospects_leads.prospect_id) as prospect_id,
        coalesce(prospects_contacts.heap_id, prospects_leads.heap_id) as heap_id,
        coalesce(prospects_contacts.lead_source, prospects_leads.lead_source) as lead_source,
        coalesce(prospects_contacts.lead_source_type, prospects_leads.lead_source_type) as lead_source_type,
        coalesce(prospects_contacts.lead_source_details, prospects_leads.lead_source_details) as lead_source_details,
        coalesce(prospects_contacts.prospect_country_name, prospects_leads.prospect_country_name) as prospect_country_name,
        coalesce(prospects_contacts.prospect_company_size, prospects_leads.prospect_company_size) as prospect_company_size,
        coalesce(prospects_contacts.marketing_qualified, prospects_leads.marketing_qualified) as marketing_qualified,
        coalesce(prospects_contacts.demo_booked, prospects_leads.demo_booked) as demo_booked,
        coalesce(prospects_contacts.sales_working, prospects_leads.sales_working) as sales_working,
        coalesce(prospects_contacts.prospect_created_at, prospects_leads.prospect_created_at) as prospect_created_at,
        coalesce(prospects_contacts.marketing_qualified_at, prospects_leads.marketing_qualified_at) as marketing_qualified_at,
        coalesce(prospects_contacts.sales_working_at, prospects_leads.sales_working_at) as sales_working_at,
        coalesce(prospects_contacts.first_demo_date, prospects_leads.first_demo_date) as first_demo_date
    from touchpoints
        left join prospects prospects_contacts
            on touchpoints.contact_id is not null
                and touchpoints.contact_id = prospects_contacts.contact_id
        left join prospects prospects_leads
            on touchpoints.contact_id is null
                and touchpoints.lead_id = prospects_leads.lead_id
    where
        touchpoints.touched_at > dateadd('days',
                                         -90,
                                         coalesce(prospects_contacts.prospect_created_at,
                                                  prospects_leads.prospect_created_at)
                                         )
        and touchpoints.touched_at < dateadd('hour',
                                             1,
                                             coalesce(prospects_contacts.sales_working_at,
                                                      prospects_contacts.marketing_qualified_at,
                                                      prospects_leads.sales_working_at,
                                                      prospects_leads.marketing_qualified_at,
                                                      current_timestamp)
                                             )
),

with_rank as (
    select
        *,
        row_number() over (partition by prospect_id order by touched_at) as event_rank_asc,
        row_number() over (partition by prospect_id order by touched_at desc) as event_rank_desc,
        count(sf_campaign_type) over (partition by prospect_id
                                   order by touched_at
                                   rows between unbounded preceding and current row) as conversion_rank,
        count(touchpoint_id) over (partition by prospect_id) as num_touches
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
        1.0 * unweighted_position_decay / (total_rank + 1) as multiplier
    from with_first_touch_boost
)

select
    -- IDs
    touchpoint_id,
    prospect_id,
    lead_id,
    contact_id,
    sf_campaign_id,
    heap_id,

    -- Sources
    lead_source,
    lead_source_type,
    lead_source_details,
    touchpoint_source,

    -- UTMs
    utm_medium,
    utm_source,
    utm_campaign,
    utm_content,
    utm_term,

    -- Other touchpoint info
    sf_campaign_name,
    touchpoint_category,
    prospect_country_name,
    prospect_company_size,
    days_since_last_touch,

    -- Attribution multipliers
    fifty_fifty_multiplier,
    multiplier,

    -- Conversions
    marketing_qualified,
    demo_booked,
    sales_working,
    downloads,

    -- Milestones
    touched_at,
    prospect_created_at,
    marketing_qualified_at,
    sales_working_at,
    first_demo_date

from with_attribution
