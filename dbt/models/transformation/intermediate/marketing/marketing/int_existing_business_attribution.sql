-- int_existing_business_attribution.sql

{{ config(
    schema = "marketing",
    materialized = "table",
    tags = ["salesforce"]
) }}

-- Import Salesforce models
with opportunities_base as (
    select *
    from {{ ref('int_salesforce_opportunities') }}
    where opportunity_type != 'New Business'
),

contact_roles as (
    select * from {{ ref('stg_salesforce_deel__opportunity_contact_roles') }}
),

opportunity_line_items as (
    select * from {{ ref('int_salesforce_opportunity_line_items') }}
),

touchpoints as (
    select *
    from {{ ref('int_attribution_touchpoints') }}
    where touchpoint_source in ('salesforce', 'braze')
),

-- Pick out opportunity fields
opportunities as (
    select
        opportunity_id,
        account_id,
        opportunity_name,
        opportunity_type,
        stage_name,
        case
            when qualifying_source_category in ('Inbound Marketing Direct', 'Inbound Marketing Influenced Demo') then 'Inbound Marketing Direct'
            when
                qualifying_source_category in (
                    'Inbound Marketing Influenced', 'Inbound Marketing Influenced Demo with Evidence'
                ) then 'Inbound Marketing Influenced'
        end as qualifying_source_category,
        opportunity_created_at,
        sales_qualified_date,
        opportunity_close_date,
        iff(sales_qualified_date is not null, 1, 0) as sales_qualified,
        iff(qualified_meeting_date is not null, 1, 0) as qualified_meeting,
        iff(opportunity_close_date is not null and stage_name = 'Closed Won', 1, 0) as closed_won,
        sqo_closed_won_ratio_last_month
    from opportunities_base
),

-- Contact Roles is used to identify all contacts linked to an opportunity
contact_roles_distinct as (
    select distinct
        opportunity_id,
        contact_id
    from contact_roles
),

-- Add on opportunity_id to above touchpoint CTE
touchpoints_opportunitity_id as (
    select
        touchpoints.*,
        contact_roles_distinct.opportunity_id
    from
        touchpoints
        left join contact_roles_distinct
            on touchpoints.contact_id = contact_roles_distinct.contact_id
),

-- Join touchpoints to opportunity metrics
touchpoints_opportunities as (
    select
        toi.* exclude (account_id, opportunity_id),
        o.opportunity_id,
        o.account_id,
        o.opportunity_name,
        o.opportunity_type,
        o.stage_name,
        o.opportunity_created_at,
        o.sales_qualified_date,
        o.opportunity_close_date,
        o.sales_qualified,
        o.qualified_meeting,
        o.closed_won,
        o.sqo_closed_won_ratio_last_month
    from
        opportunities as o
        left join
            touchpoints_opportunitity_id as toi
            on
                o.opportunity_id = toi.opportunity_id
                and toi.touched_at::date between dateadd('days', -90, o.opportunity_created_at) and o.opportunity_created_at::date
),

with_opportunity_multiplier as (
    select
        *,
        count(*) over (partition by opportunity_id) as num_touches,
        1 / num_touches as opportunity_multiplier
    from touchpoints_opportunities
),

opportunity_line_item_products as (
    select
        opportunity_id,
        business_unit,
        primary_product_code,
        1 / count(primary_product_code) over (partition by opportunity_id) as product_opportunity_multiplier,
        sum(expected_mrr * 12) as expected_arr
    from opportunity_line_items
    group by 1, 2, 3
),

touchpoint_conversions as (
    select
        -- IDs
        wom.touchpoint_id,
        wom.opportunity_id,
        wom.account_id,
        wom.contact_id,
        wom.salesforce_campaign_id,

        -- Strings
        wom.utm_medium,
        wom.utm_source,
        wom.utm_campaign,
        wom.utm_content,
        wom.utm_term,
        wom.utm_place,
        wom.salesforce_campaign_name,
        wom.touchpoint_source,
        coalesce(olip.business_unit, 'no_products') as business_unit,
        coalesce(olip.primary_product_code, 'no_products') as primary_product_code,

        -- Numerics
        wom.opportunity_multiplier,
        coalesce(olip.product_opportunity_multiplier, 1) as product_opportunity_multiplier,
        wom.qualified_meeting,
        wom.sales_qualified,
        wom.closed_won,
        wom.sqo_closed_won_ratio_last_month,
        olip.expected_arr,

        -- Dates
        wom.sales_qualified_date,
        wom.opportunity_close_date,

        -- Timestamps
        wom.touched_at,
        wom.opportunity_created_at

    from
        with_opportunity_multiplier as wom
        left join opportunity_line_item_products as olip
            on wom.opportunity_id = olip.opportunity_id
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key([
            'touchpoint_id',
            'opportunity_id',
            'primary_product_code'
            ]
        ) }} as unique_key,
        *
    from touchpoint_conversions
)

select * from final
