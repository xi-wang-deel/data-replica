-- int_tmp_attribution.sql

{{ config(
   schema = 'marketing',
   materialized = 'table',
   tags = ['salesforce']
) }}

-- Import Salesforce models
with opportunities as (
    select
        *,
        qualifying_source_category in ('Inbound Marketing Direct', 'Inbound Product') as is_marketing_direct,
        qualifying_source_category in ('Inbound Marketing Influenced', 'Inbound Marketing Influenced Demo') as is_marketing_influenced,
        iff(is_marketing_direct, 1, 0) as marketing_direct,
        iff(is_marketing_influenced, 1, 0) as marketing_influenced,
        iff(sales_qualified_date is not null, 1, 0) as sales_qualified,
        iff(opportunity_won_date is not null, 1, 0) as closed_won
    from {{ ref('int_salesforce_opportunities') }}
),

opportunity_line_items as (
    select
        opportunity_id,
        business_unit,
        primary_product_code,
        opportunity_type_gtm,
        count(primary_product_code) over (partition by opportunity_id) as opportunity_num_items,
        sum(expected_mrr) as expected_mrr,
        sum(expected_mrr * 12) as expected_arr
    from {{ ref('int_salesforce_opportunity_line_items') }}
    group by 1, 2, 3, 4
),

accounts as (
    select * from {{ ref('stg_salesforce_deel__accounts') }}
),

-- Contact Roles is used to identify all contacts linked to an opportunity
opportunity_contact_roles as (
    select distinct
        opportunity_id,
        contact_id
    from {{ ref('stg_salesforce_deel__opportunity_contact_roles') }}
),

touchpoints as (
    select *
    from {{ ref('int_attribution_touchpoints') }}
),

touchpoints_with_opportunity_id as (
    select
        t.touchpoint_id,
        t.touched_at,
        t.salesforce_campaign_id,
        lower(t.utm_medium) as utm_medium,
        lower(t.utm_source) as utm_source,
        lower(t.utm_campaign) as utm_campaign,
        lower(t.utm_content) as utm_content,
        lower(t.utm_term) as utm_term,
        lower(t.utm_place) as utm_place,
        t.is_searchbrand_type,
        t.is_abm_campaign,
        t.salesforce_campaign_name,
        t.touchpoint_source,
        ocr.opportunity_id
    from
        touchpoints as t
        left join opportunity_contact_roles as ocr
            on t.contact_id = ocr.contact_id
),

marketing_programs as (
    select * from {{ ref('int_marketing_programs') }}
),

marketing_campaigns as (
    select
        *,
        /* The logic to determine if a campaign is a searchbrand campaign is unreliable due to ID-like utm_campaign from touchpoints.
           Creating marketing_program_adjusted just to enable join with touchpoints data, with corrections to be applied later.
        */
        iff(marketing_program = 'paid_brand_search', 'paid_search', marketing_program) as marketing_program_adjusted
    from {{ ref('int_tmp_marketing_campaigns') }}
),

-- Join touchpoints to opportunities
touchpoints_opportunities as (
    select
        o.opportunity_id,
        o.account_id,
        o.opportunity_created_at,
        o.qualifying_source_category,
        o.is_marketing_direct,
        o.is_marketing_influenced,
        o.marketing_direct,
        o.marketing_influenced,
        o.sales_qualified_date,
        o.sales_qualified,
        o.opportunity_won_date,
        o.closed_won,
        o.sqo_closed_won_ratio_last_month,
        o.stage_name,
        o.opportunity_owner_region,
        o.opportunity_owner_sub_region,
        o.opportunity_owner_segment,
        twoi.* exclude (opportunity_id),
        {{ dbt_utils.generate_surrogate_key(['twoi.utm_medium', 'twoi.utm_source', 'twoi.is_searchbrand_type', 'twoi.is_abm_campaign']) }} as marketing_program_unique_key,
        coalesce(count(twoi.touchpoint_id) over (partition by twoi.opportunity_id), 1) as opportunity_num_touches
    from
        opportunities as o
        left join touchpoints_with_opportunity_id as twoi
            on
                o.opportunity_id = twoi.opportunity_id
                and twoi.touched_at::date between dateadd('days', -90, o.opportunity_created_at) and o.opportunity_created_at::date
),


touchpoints_conversions as (
    select
        -- IDs
        topp.touchpoint_id,
        topp.account_id,
        topp.salesforce_campaign_id,
        topp.opportunity_id,

        -- Strings
        coalesce(ac.account_country_iso_code, 'no_country_attributed') as country_code,
        topp.utm_medium,
        coalesce(topp.utm_source, 'no_traffic_source_attributed') as utm_source,
        coalesce(topp.utm_campaign, 'no_campaign_attributed') as utm_campaign,
        coalesce(topp.utm_content, 'no_ad_attributed') as utm_content,
        topp.utm_term,
        topp.utm_place,
        topp.salesforce_campaign_name,
        topp.touchpoint_source,
        topp.qualifying_source_category,
        coalesce(oli.opportunity_type_gtm, 'no_products') as opportunity_type_gtm,
        coalesce(oli.business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(oli.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        coalesce(topp.opportunity_owner_sub_region, 'no_sub_region_attributed') as opportunity_owner_sub_region,
        coalesce(topp.opportunity_owner_segment, 'no_segment_attributed') as opportunity_owner_segment,
        coalesce(topp.opportunity_owner_region, 'no_sub_region_attributed') as opportunity_owner_region,
        coalesce(mp.marketing_program, 'no_marketing_program_attributed') as marketing_program,
        coalesce(mp.marketing_team, 'no_marketing_team_attributed') as marketing_team,

        -- Numerics
        topp.marketing_direct,
        topp.marketing_influenced,
        topp.sales_qualified,
        topp.closed_won,
        oli.expected_arr as pipeline_arr_generated,
        oli.expected_mrr as pipeline_mrr_generated,
        topp.sqo_closed_won_ratio_last_month * oli.expected_arr as estimated_arr_forecast,
        iff(topp.stage_name = 'Closed Won', oli.expected_arr, 0) as closed_won_arr,
        1 / iff(oli.opportunity_num_items = 0, 1, coalesce(oli.opportunity_num_items, 1)) as product_opportunity_multiplier,
        1 / iff(topp.opportunity_num_touches = 0, 1, topp.opportunity_num_touches) as opportunity_multiplier,

        -- Booleans
        topp.is_marketing_direct,
        topp.is_marketing_influenced,

        -- Dates
        topp.sales_qualified_date,
        topp.opportunity_won_date,

        -- Timestamps
        topp.touched_at,
        topp.opportunity_created_at

    from
        touchpoints_opportunities as topp
        left join opportunity_line_items as oli
            on topp.opportunity_id = oli.opportunity_id
        left join accounts as ac
            on topp.account_id = ac.account_id
        left join marketing_programs as mp
            on topp.marketing_program_unique_key = mp.unique_key
),

marketing_programs_fixed as (
    select
        tc.* exclude (marketing_program),
        /* Get the correct marketing programs based on reliable searchbrand flag in marketing_campaigns which were all set to 'paid_search' previously*/
        iff(mc.is_searchbrand_type = true and mc.marketing_program_adjusted = 'paid_search', mc.marketing_program, tc.marketing_program) as marketing_program,
        coalesce(mc.funnel_stage, 'no_funnel_stage_attributed') as funnel_stage
    from touchpoints_conversions as tc
        left join marketing_campaigns as mc
            on tc.utm_source = mc.utm_source
            and tc.utm_campaign = mc.campaign_join_key
            and tc.marketing_program = mc.marketing_program_adjusted
),

final as (
    select
       {{ dbt_utils.generate_surrogate_key([
           'touchpoint_id',
           'account_id',
           'opportunity_id',
           'business_unit',
           'primary_product_code'
           ]
       ) }} as unique_key,
        *
    from marketing_programs_fixed
)


select * from final
