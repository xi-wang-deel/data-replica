-- int_attribution

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['daily'],
    enabled = False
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
    {{ dbt_utils.generate_surrogate_key(['prospects.touchpoint_id',
                            'opportunities.opportunity_id'
                            ]
    ) }} as unique_key,
    prospects.touchpoint_id,
    prospects.prospect_id,
    prospects.contact_id,
    prospects.lead_id,
    prospects.hubspot_id,
    opportunities.opportunity_id,
    opportunities.opportunity_owner_id,
    prospects.account_id,
    prospects.heap_id,
    prospects.prospect_owner_id,
    prospects.prospect_sdr_owner_id,
    prospects.amplitude_device_id,
    prospects.amplitude_session_id,
    prospects.salesforce_campaign_id,

    -- Strings
    prospects.prospect_email,
    prospects.utm_medium,
    prospects.utm_source,
    prospects.utm_campaign,
    prospects.utm_content,
    prospects.utm_term,
    prospects.utm_place,
    prospects.referrer,
    prospects.salesforce_campaign_name,
    prospects.lead_source_category,
    prospects.lead_source_assets,
    prospects.prospect_status,
    prospects.prospect_country_name,
    prospects.prospect_company,
    prospects.prospect_company_website,
    prospects.prospect_frontier_score,
    prospects.prospect_company_industry,
    prospects.prospect_company_size,
    prospects.prospect_company_size_segment,
    prospects.touchpoint_source,
    prospects.touchpoint_category,
    opportunities.opportunity_name,
    opportunities.opportunity_type,
    opportunities.opportunity_type_gtm,
    opportunities.stage_name,
    opportunities.product_code_list,
    opportunities.qualifying_source_category,
    prospects.products_of_interest,
    prospects.mql_reason,
    prospects.mql_reason_details,

    -- Numerics
    prospects.days_since_last_touch,
    1.0 * prospects.multiplier
    / coalesce(opportunities_by_touchpoint.num_opportunities_divider, 1) as prospect_multiplier,
    opportunities.multiplier as opportunity_multiplier,
    prospects.marketing_qualified,
    prospects.sales_ready,
    prospects.demo_occurred,
    prospects.sales_working,
    opportunities.sales_qualified,
    opportunities.closed_won,
    prospects.downloads,
    opportunities.pipeline_arr_generated,
    opportunities.pipeline_arr_open,
    opportunities.closed_won_arr_forecast,
    opportunities.realized_revenue,
    opportunities.estimated_sqo_arr_forecast,

    -- Timestamps
    prospects.touched_at,
    prospects.prospect_created_at,
    prospects.marketing_qualified_at,
    prospects.sales_ready_date,
    prospects.sales_working_at,
    prospects.first_demo_occurred_date,
    opportunities.opportunity_created_at,
    opportunities.sales_qualified_date,
    opportunities.opportunity_close_date,

    -- Booleans
    prospects.is_demandbase_paid_abm_account,
    prospects.is_demandbase_lifecycle_abm_account

from
    prospects
    left join opportunities
        on prospects.touchpoint_id = opportunities.touchpoint_id
    left join opportunities_by_touchpoint
        on prospects.touchpoint_id = opportunities_by_touchpoint.touchpoint_id
