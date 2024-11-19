-- int_new_business_attribution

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
    from {{ ref('int_salesforce_opportunities') }} -- TO DO: update with int_salesforce_opportunity_type_gtm model and opportunity_type_gtm field
    where opportunity_type_gtm = 'new_logo'
),


opportunity_line_items as (
    select
        opportunity_id,
        business_unit,
        primary_product_code,
        count(primary_product_code) over (partition by opportunity_id) as opportunity_num_items,
        sum(expected_mrr) as expected_mrr,
        sum(expected_mrr * 12) as expected_arr
    from {{ ref('int_salesforce_opportunity_line_items') }}
    group by 1, 2, 3
),


accounts as (
    select * from {{ ref('stg_salesforce_deel__accounts') }}
),


account_owner as (
    select
        user_id,
        region,
        sub_region,
        segment
    from {{ ref('stg_salesforce_deel__users') }}
),


contacts as (
    select * from {{ ref('stg_salesforce_deel__contacts') }}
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
    where touchpoint_source != 'braze'
),


touchpoints_with_opportunity_id as (
    select
        t.*,
        ocr.opportunity_id
    from
        touchpoints as t
        left join opportunity_contact_roles as ocr
            on t.contact_id = ocr.contact_id
),


account_conversions as (
    select
        a.account_id,
        a.account_country_iso_code,
        ao.region as account_owner_region,
        ao.sub_region as account_owner_sub_region,
        ao.segment as account_owner_segment,
        max(iff(c.marketing_qualified_at is not null, 1, 0)) as accounts_marketing_qualified,
        max(iff(c.first_demo_occurred_date is not null, 1, 0)) as accounts_demo_occurred,
        max(iff(c.sales_ready_date is not null, 1, 0)) as accounts_sales_ready,
        max(iff(c.sales_working_at is not null, 1, 0)) as accounts_sales_working
    from
        accounts as a
        left join contacts as c
            on a.account_id = c.account_id
        left join account_owner as ao
            on a.account_owner_id = ao.user_id
    group by all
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
        o.closed_won,
        o.sqo_closed_won_ratio_last_month,
        o.stage_name,
        o.opportunity_owner_region,
        o.opportunity_owner_sub_region,
        o.opportunity_owner_segment,
        twoi.* exclude (account_id, opportunity_id),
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
        ac.account_country_iso_code,
        lower(topp.utm_medium) as utm_medium,
        lower(topp.utm_source) as utm_source,
        lower(topp.utm_campaign) as utm_campaign,
        topp.utm_content,
        topp.utm_term,
        topp.utm_place,
        topp.salesforce_campaign_name,
        topp.touchpoint_source,
        topp.qualifying_source_category,
        coalesce(oli.business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(oli.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        coalesce(ac.account_owner_region, 'no_region_attributed') as account_owner_region,
        coalesce(ac.account_owner_sub_region, 'no_sub_region_attributed') as account_owner_sub_region,
        coalesce(ac.account_owner_segment, 'no_segment_attributed') as account_owner_segment,
        coalesce(topp.opportunity_owner_sub_region, 'no_sub_region_attributed') as opportunity_owner_sub_region,
        coalesce(topp.opportunity_owner_segment, 'no_segment_attributed') as opportunity_owner_segment,
        coalesce(topp.opportunity_owner_region, 'no_sub_region_attributed') as opportunity_owner_region,

        -- Numerics
        ac.accounts_marketing_qualified,
        ac.accounts_demo_occurred,
        ac.accounts_sales_ready,
        ac.accounts_sales_working,
        topp.marketing_direct,
        topp.marketing_influenced,
        topp.sales_qualified,
        topp.closed_won,
        oli.expected_arr as pipeline_arr_generated,
        oli.expected_mrr as pipeline_mrr_generated,
        topp.sqo_closed_won_ratio_last_month * oli.expected_arr as estimated_arr_forecast,
        iff(topp.stage_name = 'Closed Won', oli.expected_arr, 0) as closed_won_arr,
        1 / iff(oli.opportunity_num_items = 0, 1, oli.opportunity_num_items) as product_opportunity_multiplier,
        1 / iff(topp.opportunity_num_touches = 0, 1, topp.opportunity_num_touches) as opportunity_multiplier,
        -- account gets the touches of all its Opps!
        coalesce(count(topp.touchpoint_id) over (partition by topp.account_id), 1) as account_num_touches,
        1 / iff(account_num_touches = 0, 1, account_num_touches) as account_multiplier,

        -- Booleans
        topp.is_marketing_direct,
        topp.is_marketing_influenced,

        -- Dates
        topp.sales_qualified_date,

        -- Timestamps
        topp.touched_at

    from
        touchpoints_opportunities as topp
        left join opportunity_line_items as oli
            on topp.opportunity_id = oli.opportunity_id
        left join account_conversions as ac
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
