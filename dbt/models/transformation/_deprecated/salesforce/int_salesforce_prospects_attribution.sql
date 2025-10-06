-- int_salesforce_prospects_attribution

{{ config(
    schema = 'salesforce',
    materialized = 'table',
    tags = ['daily'],
    enabled = False
) }}

with prospects_base as (
    select * from {{ ref('int_salesforce_prospects') }}
),

prospects as (
    select
        -- UTM params should come from touchpoints
        * exclude (utm_campaign, utm_medium, utm_source, utm_content, utm_term, utm_place, is_abm_campaign,
            is_searchbrand_type, marketing_program, marketing_team, funnel_stage, marketing_campaign_unique_key, marketing_program_unique_key),
        iff(marketing_qualified_at is not null, 1, 0) as marketing_qualified,
        iff(sales_ready_date is not null, 1, 0) as sales_ready,
        iff(first_demo_occurred_date is not null, 1, 0) as demo_occurred,
        iff(sales_working_at is not null, 1, 0) as sales_working
    from prospects_base
),

touchpoints as (
    select * from {{ ref('int_attribution_touchpoints') }}
    where touchpoint_source != 'braze'
),

touchpoints_prospects as (
    select
        {{ dbt_utils.star(ref('int_attribution_touchpoints'), except=['prospect_id', 'contact_id', 'account_id']) }},
        prospects.*
    from
        touchpoints
        inner join prospects
            on touchpoints.prospect_id = prospects.prospect_id
    where
        touchpoints.touched_at > dateadd('days', -90, prospects.prospect_created_at)
        and touchpoints.touched_at::date <= coalesce(prospects.first_demo_occurred_date, current_timestamp)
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
        account_id,
        hubspot_id,
        heap_id,
        prospect_owner_id,
        prospect_sdr_owner_id,
        amplitude_device_id,
        amplitude_session_id,
        salesforce_campaign_id,

        -- Sources
        prospect_email,
        case
            when lead_source_category is null then null
            when lead_source_category in ('Inbound-Marketing', 'Inbound-Product') then 'Marketing Direct'
            else 'Marketing Influenced'
        end as lead_source_category,
        iff(lead_source_assets in ('Demo', 'Content Download'), lead_source_assets, null) as lead_source_assets,
        touchpoint_source,
        touchpoint_category,
        salesforce_campaign_name,

        -- UTMs
        -- If UTM Medium is null and touchpoint happens on the same date as lead creation, use organic lead source as
        -- UTM Medium
        coalesce(
            utm_medium,
            iff(touched_at::date = prospect_created_at::date, organic_lead_source, null)
        ) as utm_medium,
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
        prospect_frontier_score,
        prospect_company_industry,
        prospect_company_size,
        prospect_company_size_segment,
        days_since_last_touch,
        products_of_interest,
        mql_reason,
        mql_reason_details,

        -- Attribution multipliers
        multiplier,

        -- Conversions
        marketing_qualified,
        sales_ready,
        demo_occurred,
        sales_working,
        downloads,

        -- Milestones
        touched_at,
        prospect_created_at,
        marketing_qualified_at,
        sales_ready_date,
        sales_working_at,
        first_demo_occurred_date,

        -- Booleans
        is_demandbase_paid_abm_account,
        is_demandbase_lifecycle_abm_account

    from with_attribution
)

select * from final
