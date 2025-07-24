-- int_tmp_attribution

{{ config(
   schema = 'marketing',
   materialized = 'table',
   tags = ['bi_daily']
) }}


-- Import Salesforce models
with opportunities as (
    select
        *,
        qualifying_source_category in ('Inbound Marketing Direct', 'Inbound Product', 'Direct Website Demo', 'In-App Demo', 'Self Sign Up')
            as is_marketing_direct,
        qualifying_source_category in ('Inbound Marketing Influenced', 'Inbound Marketing Influenced Demo', 'Marketing Influenced')
            as is_marketing_influenced,
        iff(is_marketing_direct, 1, 0) as marketing_direct,
        iff(is_marketing_influenced, 1, 0) as marketing_influenced,
        iff(sales_qualified_date is not null, 1, 0) as sales_qualified,
        iff(opportunity_won_date is not null, 1, 0) as won
    from {{ ref('int_salesforce_opportunities') }}
),

opportunity_line_items as (
    select
        opportunity_id,
        business_unit,
        primary_product_code,
        count(primary_product_code) over (partition by opportunity_id) as opportunity_num_items,
        sum(expected_mrr) as expected_mrr,
        sum((expected_mrr * 12) + expected_one_time_revenue) as expected_arr
    from {{ ref('int_salesforce_opportunity_line_items') }}
    group by 1, 2, 3
),

accounts as (
    select * from {{ ref('stg_salesforce_deel__accounts') }}
),

-- Contact Roles is used to identify all contacts linked to an opportunity
opportunity_contacts as (
    select
        opportunity_id,
        contact_id
    from {{ ref('int_salesforce_opportunity_contacts') }}
),

touchpoints as (
    select *
    from {{ ref('int_attribution_touchpoints') }}
),

touchpoints_with_opportunity_id as (
    select
        t.*,
        oc.opportunity_id
    from
        touchpoints as t
        left join opportunity_contacts as oc
            on t.contact_id = oc.contact_id
),

-- Join touchpoints to opportunities
touchpoints_opportunities as (
    select
        o.opportunity_id,
        o.account_id,
        o.opportunity_created_at,
        o.qualifying_source_category,
        o.opportunity_type_gtm,
        o.is_won,
        o.is_marketing_direct,
        o.is_marketing_influenced,
        o.marketing_direct,
        o.marketing_influenced,
        o.sales_qualified_date,
        o.sales_qualified,
        o.opportunity_won_date,
        o.won,
        o.closed_won_arr_ratio_last_month,
        o.closed_arr_last_month,
        o.closed_won_arr_last_month,
        o.estimated_arr_category,
        o.opportunity_owner_region,
        o.opportunity_owner_sub_region,
        o.opportunity_owner_segment,
        o.lost_reason,
        o.lost_sub_reason,
        o.loss_detail,
        twoi.* exclude (opportunity_id, account_id),
        coalesce(count(twoi.touchpoint_id) over (partition by twoi.opportunity_id), 1) as opportunity_num_touches
    from
        opportunities as o
        left join touchpoints_with_opportunity_id as twoi
            on
                o.opportunity_id = twoi.opportunity_id
                and twoi.touched_at::date between dateadd('days', -180, o.sales_qualified_date) and o.sales_qualified_date
),

touchpoints_conversions as (
    select
        -- IDs
        topp.touchpoint_id,
        topp.account_id,
        topp.salesforce_campaign_id,
        topp.opportunity_id,

        -- Strings
        ac.account_name,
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
        topp.lost_reason,
        topp.lost_sub_reason,
        topp.loss_detail,
        coalesce(topp.opportunity_type_gtm, 'no_products') as opportunity_type_gtm,
        coalesce(oli.business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(oli.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        coalesce(topp.opportunity_owner_sub_region, 'no_sub_region_attributed') as opportunity_owner_sub_region,
        coalesce(topp.opportunity_owner_segment, 'no_segment_attributed') as opportunity_owner_segment,
        coalesce(topp.opportunity_owner_region, 'no_region_attributed') as opportunity_owner_region,
        coalesce(topp.marketing_program, 'no_marketing_program_attributed') as marketing_program,
        coalesce(topp.marketing_team, 'no_marketing_team_attributed') as marketing_team,
        coalesce(topp.funnel_stage, 'no_funnel_stage_attributed') as funnel_stage,

        -- Numerics
        topp.marketing_direct,
        topp.marketing_influenced,
        topp.sales_qualified,
        topp.won,
        oli.expected_arr as pipeline_arr_generated,
        oli.expected_mrr as pipeline_mrr_generated,
        topp.closed_won_arr_ratio_last_month,
        topp.closed_arr_last_month,
        topp.closed_won_arr_last_month,
        topp.estimated_arr_category,
        topp.closed_won_arr_ratio_last_month * oli.expected_arr as estimated_arr_forecast,
        iff(topp.is_won = true, oli.expected_arr, 0) as won_arr,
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
    from touchpoints_conversions
)

select * from final
