-- int_new_business_attribution.sql

{{ config(
    schema = "marketing",
    materialized = "view",
    tags = ["salesforce"]
) }}

-- Import Salesforce models
with opportunities as (
    select *
    from {{ ref('int_salesforce_opportunities') }}
    where opportunity_type = 'New Business'
),

opportunity_line_items as (
    select * from {{ ref('int_salesforce_opportunity_line_items') }}
),

accounts as (
    select * from {{ ref('stg_salesforce_deel__accounts') }}
),

contacts as (
    select * from {{ ref('stg_salesforce_deel__contacts') }}
),

touchpoints as (
    select *
    from {{ ref('int_attribution_touchpoints') }}
    where touchpoint_source != 'braze'
),

account_opportunities as (
    select
        o.account_id,
        oli.business_unit,
        oli.primary_product_code,
        count(*) over (partition by o.account_id) as num_line_items,
        1 / iff(num_line_items = 0, 1, num_line_items) as product_account_multiplier,
        max(case when o.sales_qualified_date is not null then 1 else 0 end) as accounts_sales_qualified,
        max(case when o.closed_won_date is not null then 1 else 0 end) as accounts_closed_won,
        min(o.sales_qualified_date) as first_sales_qualified_date,
        sum(oli.expected_mrr * 12) as pipeline_arr_generated,
        sum(o.sqo_closed_won_ratio_last_month * oli.expected_mrr * 12) as estimated_arr_forecast,
        sum(iff(o.stage_name = 'Closed Won', oli.expected_mrr * 12, 0)) as closed_won_arr
    from
        opportunities as o
        left join opportunity_line_items as oli
            on o.opportunity_id = oli.opportunity_id
    group by 1, 2, 3
),

-- Pick out opportunity fields
account_conversions as (
    select
        a.account_id,
        max(iff(c.marketing_qualified_at is not null, 1, 0)) as accounts_marketing_qualified,
        max(iff(c.first_demo_occurred_date is not null, 1, 0)) as accounts_demo_occurred,
        max(iff(c.sales_ready_date is not null, 1, 0)) as accounts_sales_ready,
        max(iff(c.sales_working_at is not null, 1, 0)) as accounts_sales_working,
        min(c.contact_created_at) as first_contact_created_at,
        max(o.opportunity_created_at) as last_new_business_opportunity_created_at
    from
        accounts as a
        left join contacts as c
            on a.account_id = c.account_id
        left join opportunities as o
            on a.account_id = o.account_id
    group by 1
),

-- Join touchpoints to conversion metrics
touchpoints_accounts as (
    select
        t.* exclude (account_id),
        ac.*,
        count(*) over (partition by ac.account_id) as num_touches
    from
        account_conversions as ac
        left join touchpoints as t
            on
                ac.account_id = t.account_id
                and t.touched_at::date between dateadd(
                    'days', -90, ac.first_contact_created_at::date
                ) and ac.last_new_business_opportunity_created_at::date
),

touchpoints_conversions as (
    select
        -- IDs
        ta.touchpoint_id,
        ta.account_id,
        ta.salesforce_campaign_id,

        -- Strings
        ta.utm_medium,
        ta.utm_source,
        ta.utm_campaign,
        ta.utm_content,
        ta.utm_term,
        ta.utm_place,
        ta.salesforce_campaign_name,
        ta.touchpoint_source,
        coalesce(ao.business_unit, 'no_products') as business_unit,
        coalesce(ao.primary_product_code, 'no_products') as primary_product_code,

        -- Numerics
        ta.accounts_marketing_qualified,
        ta.accounts_demo_occurred,
        ta.accounts_sales_ready,
        ta.accounts_sales_working,
        ao.accounts_sales_qualified,
        ao.accounts_closed_won,
        ao.pipeline_arr_generated,
        ao.estimated_arr_forecast,
        ao.closed_won_arr,
        1 / coalesce(ta.num_touches, 1) as account_multiplier,
        ao.product_account_multiplier,

        -- Timestamps
        ta.touched_at,
        ta.first_contact_created_at,
        ta.last_new_business_opportunity_created_at,
        ao.first_sales_qualified_date

    from
        touchpoints_accounts as ta
        left join account_opportunities as ao
            on ta.account_id = ao.account_id
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key([
            'touchpoint_id',
            'account_id',
            'business_unit',
            'primary_product_code'
            ]
        ) }} as unique_key,
        *
    from touchpoints_conversions
)

select * from final
