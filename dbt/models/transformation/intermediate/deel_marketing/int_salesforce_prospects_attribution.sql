-- int_salesforce_prospects_attribution.sql

{{ config(
    schema = "marketing",
    materialized = "view",
    tags = ["salesforce"]
) }}

with prospects_base as (
    select * from {{ ref('int_salesforce_prospects') }}
),

prospects as (
    select
        prospect_id,
        lead_id,
        contact_id,
        hubspot_id,
        heap_id,
        amplitude_device_id,
        amplitude_session_id,
        prospect_email,
        lead_source,
        lead_source_type,
        lead_source_details,
        lead_source_assets,
        prospect_status,
        prospect_country_name,
        prospect_company,
        prospect_company_website,
        prospect_company_industry,
        prospect_company_size,
        prospect_company_size_segment,
        prospect_created_at,
        marketing_qualified_at,
        sales_working_at,
        first_demo_occurred_date,
        iff(marketing_qualified_at is not null, 1, 0) as marketing_qualified,
        iff(first_demo_occurred_date is not null, 1, 0) as demo_occurred,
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
        coalesce(prospects_contacts.hubspot_id, prospects_leads.hubspot_id) as hubspot_id,
        coalesce(prospects_contacts.heap_id, prospects_leads.heap_id) as heap_id,
        coalesce(prospects_contacts.amplitude_device_id, prospects_leads.amplitude_device_id) as amplitude_device_id,
        coalesce(
            prospects_contacts.amplitude_session_id,
            prospects_contacts.amplitude_session_id
        ) as amplitude_session_id,
        coalesce(prospects_contacts.prospect_email, prospects_leads.prospect_email) as prospect_email,
        coalesce(prospects_contacts.lead_source, prospects_leads.lead_source) as lead_source,
        coalesce(prospects_contacts.lead_source_type, prospects_leads.lead_source_type) as lead_source_type,
        coalesce(prospects_contacts.lead_source_details, prospects_leads.lead_source_details) as lead_source_details,
        coalesce(prospects_contacts.lead_source_assets, prospects_leads.lead_source_assets) as lead_source_assets,
        coalesce(prospects_contacts.prospect_status, prospects_leads.prospect_status) as prospect_status,
        coalesce(
            prospects_contacts.prospect_country_name,
            prospects_leads.prospect_country_name
        ) as prospect_country_name,
        coalesce(
            prospects_contacts.prospect_company,
            prospects_leads.prospect_company
        ) as prospect_company,
        coalesce(
            prospects_contacts.prospect_company_website,
            prospects_leads.prospect_company_website
        ) as prospect_company_website,
        coalesce(
            prospects_contacts.prospect_company_industry,
            prospects_leads.prospect_company_industry
        ) as prospect_company_industry,
        coalesce(
            prospects_contacts.prospect_company_size,
            prospects_leads.prospect_company_size
        ) as prospect_company_size,
        coalesce(
            prospects_contacts.prospect_company_size_segment,
            prospects_leads.prospect_company_size_segment
        ) as prospect_company_size_segment,
        coalesce(prospects_contacts.marketing_qualified, prospects_leads.marketing_qualified) as marketing_qualified,
        coalesce(prospects_contacts.demo_occurred, prospects_leads.demo_occurred) as demo_occurred,
        coalesce(prospects_contacts.sales_working, prospects_leads.sales_working) as sales_working,
        coalesce(prospects_contacts.prospect_created_at, prospects_leads.prospect_created_at) as prospect_created_at,
        coalesce(
            prospects_contacts.marketing_qualified_at,
            prospects_leads.marketing_qualified_at
        ) as marketing_qualified_at,
        coalesce(prospects_contacts.sales_working_at, prospects_leads.sales_working_at) as sales_working_at,
        coalesce(
            prospects_contacts.first_demo_occurred_date,
            prospects_leads.first_demo_occurred_date
        ) as first_demo_occurred_date
    from
        touchpoints
        left join prospects as prospects_contacts
            on
                touchpoints.contact_id is not null
                and touchpoints.contact_id = prospects_contacts.contact_id
        left join prospects as prospects_leads
            on
                touchpoints.contact_id is null
                and touchpoints.lead_id = prospects_leads.lead_id
    where
        touchpoints.touched_at > dateadd(
            'days',
            -90,
            coalesce(
                prospects_contacts.prospect_created_at,
                prospects_leads.prospect_created_at
            )
        )
        and touchpoints.touched_at < dateadd(
            'day',
            1,
            coalesce(
                prospects_contacts.first_demo_occurred_date,
                prospects_leads.first_demo_occurred_date,
                current_timestamp
            )
        )
),

with_rank as (
    select
        *,
        row_number() over (
            partition by prospect_id
            order by touched_at
        ) as event_rank_asc,
        row_number() over (
            partition by prospect_id
            order by touched_at desc
        ) as event_rank_desc,
        count(case when touchpoint_source = 'salesforce' then 1 end)
            over (
                partition by prospect_id
                order by touched_at
                rows between unbounded preceding and current row
            ) as conversion_rank,
        count(touchpoint_id) over (
            partition by prospect_id
        ) as num_touches
    from touchpoints_prospects
),

with_categories as (
    select
        *,
        case
            when num_touches = 1 and touchpoint_source in ('heap', 'amplitude') then 'Only Touch - Website Session'
            when num_touches = 1 and touchpoint_source = 'salesforce' then 'Only Touch - Form Fill'
            when event_rank_asc = 1 then 'Awareness'
            when demo_signups = 1 then 'Conversion Touch'
            when touchpoint_source = 'salesforce' then 'Consideration Touch'
            when days_since_last_touch >= 7 then 'Reactivation'
            when conversion_rank > 0 then 'Consideration Session'
            else 'Engagement Session'
        end as touchpoint_category
    from with_rank
),

with_attribution as (
    select
        *,
        sum(event_rank_asc) over (
            partition by prospect_id
        ) as total_rank,
        case
            when event_rank_asc = 1 then 2
            else event_rank_asc
        end as unweighted_position_decay,
        1.0 * unweighted_position_decay / (total_rank + 1) as multiplier
    from with_categories
),

final as (
    select
        -- IDs
        touchpoint_id,
        prospect_id,
        lead_id,
        contact_id,
        hubspot_id,
        heap_id,
        amplitude_device_id,
        amplitude_session_id,
        salesforce_campaign_id,

        -- Sources
        prospect_email,
        lead_source,
        lead_source_type,
        lead_source_details,
        lead_source_assets,
        touchpoint_source,
        touchpoint_category,
        salesforce_campaign_name,

        -- UTMs
        utm_medium,
        utm_source,
        utm_campaign,
        utm_content,
        utm_term,
        utm_place,

        -- Other touchpoint info
        referrer,
        prospect_status,
        prospect_country_name,
        prospect_company,
        prospect_company_website,
        prospect_company_industry,
        prospect_company_size,
        prospect_company_size_segment,
        days_since_last_touch,

        -- Attribution multipliers
        multiplier,

        -- Conversions
        marketing_qualified,
        demo_occurred,
        sales_working,
        downloads,

        -- Milestones
        touched_at,
        prospect_created_at,
        marketing_qualified_at,
        sales_working_at,
        first_demo_occurred_date

    from with_attribution
)

select * from final
