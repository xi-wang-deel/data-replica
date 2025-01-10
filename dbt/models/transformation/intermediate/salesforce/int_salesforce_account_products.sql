-- int_salesforce_account_products

{{ config(
    schema = 'salesforce',
    tags = ['salesforce'],
    materialized = 'view'
) }}

with contacts as (
    select * from {{ ref('stg_salesforce_deel__contacts') }}
),

attribution_touchpoints as (
    select
        *,
        split_part(utm_content, '_', 2) as utm_content_product
    from {{ ref('int_attribution_touchpoints') }}
),

marketing_campaigns as (
    select * from {{ ref('int_tmp_marketing_campaigns') }}
),

marketing_ads as (
    select * from {{ ref('int_marketing_ads') }}
),

ad_product_mapping as (
    select * from {{ ref('business_unit_campaign_category_mapping') }}
),

opportunities as (
    select * from {{ ref('stg_salesforce_deel__opportunities') }}
),

opportunity_line_items as (
    select * from {{ ref('int_salesforce_opportunity_line_items') }}
),

-- For the prospecting phase, gather first milestone dates by account
account_contacts as (
    select
        account_id,
        min(marketing_qualified_at::date) as marketing_qualified_date,
        min(sales_ready_date) as sales_ready_date,
        min(sales_working_at::date) as sales_working_date
    from contacts
    group by 1
),

-- Gather all products that each account has interacted with ads for (first aim to match utm_campaign, if no match
-- utm_content)
account_campaigns as (
    select distinct
        contacts.account_id,
        coalesce(
            nullif(marketing_ads.ad_primary_product_code, 'no_primary_product_attributed'),
            content_product.primary_product_code,
            attribution_touchpoints.utm_term_product,
            marketing_campaigns.primary_product_code
        ) as primary_product_code,
        coalesce(
            nullif(marketing_ads.ad_business_unit, 'no_business_unit_attributed'),
            content_product.business_unit,
            attribution_touchpoints.utm_term_business_unit,
            marketing_campaigns.business_unit
        ) as business_unit
    from
        attribution_touchpoints
        left join contacts
            on attribution_touchpoints.contact_id = contacts.contact_id
        left join marketing_campaigns
            on
                attribution_touchpoints.utm_campaign = marketing_campaigns.campaign_join_key
                and attribution_touchpoints.utm_source = marketing_campaigns.utm_source
                and attribution_touchpoints.marketing_program = marketing_campaigns.marketing_program
        left join marketing_ads
            on
                attribution_touchpoints.utm_campaign = marketing_ads.campaign_join_key
                and attribution_touchpoints.utm_source = marketing_ads.utm_source
                and attribution_touchpoints.marketing_program = marketing_ads.marketing_program
                and attribution_touchpoints.utm_content = marketing_ads.ad_name
        -- marketing_ads covers only paid ad networks, use seed for extra coverage
        left join ad_product_mapping as content_product
            on
                attribution_touchpoints.utm_content_product = content_product.domain_product_name
    where
        marketing_campaigns.primary_product_code is not null
        or content_product.domain_product_name is not null
        or marketing_ads.ad_primary_product_code is not null
        or attribution_touchpoints.utm_term_product is not null
),

-- Generate one row for each of accounts' products of interest, and pad each row with all milestone dates
account_products as (
    select
        account_contacts.account_id,
        coalesce(account_campaigns.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        coalesce(account_campaigns.business_unit, 'no_business_unit_attributed') as business_unit,
        account_contacts.marketing_qualified_date,
        account_contacts.sales_ready_date,
        account_contacts.sales_working_date,
        null as new_business_sales_qualified_date,
        null as new_business_closed_won_date,
        null as upsell_sales_qualified_date,
        null as upsell_closed_won_date,
        null as cross_sell_sales_qualified_date,
        null as cross_sell_closed_won_date
    from
        account_contacts
        left join account_campaigns
            on account_contacts.account_id = account_campaigns.account_id
),

-- Gather all products that's included in at least one of each account's opportunities
account_opportunities as (
    select
        opportunities.account_id,
        coalesce(opportunity_line_items.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        coalesce(opportunity_line_items.business_unit, 'no_business_unit_attributed') as business_unit,
        opportunities.stage_name,
        opportunities.opportunity_type,
        opportunities.sales_qualified_date,
        opportunities.opportunity_close_date
    from
        opportunities
        left join opportunity_line_items
            on opportunities.opportunity_id = opportunity_line_items.opportunity_id
),

-- Get the first date for each milestone in the sales phase, separated by product
account_opportunities_aggregated as (
    select
        current_opportunity.account_id,
        current_opportunity.primary_product_code,
        current_opportunity.business_unit,
        null as marketing_qualified_date,
        null as sales_ready_date,
        null as sales_working_date,
        min(
            case when current_opportunity.opportunity_type = 'New Business' then current_opportunity.sales_qualified_date
            end
        ) as new_business_sales_qualified_date,
        min(case
            when current_opportunity.opportunity_type = 'New Business' and current_opportunity.stage_name = 'Closed Won'
                then current_opportunity.opportunity_close_date
        end) as new_business_closed_won_date,
        min(case
            when current_opportunity.opportunity_type != 'New Business' and previous_opportunity.account_id is not null
                then current_opportunity.sales_qualified_date
        end) as upsell_sales_qualified_date,
        min(case
            when
                current_opportunity.opportunity_type != 'New Business'
                and previous_opportunity.account_id is not null
                and current_opportunity.stage_name = 'Closed Won'
                then current_opportunity.opportunity_close_date
        end) as upsell_closed_won_date,
        min(case
            when current_opportunity.opportunity_type != 'New Business' and previous_opportunity.account_id is null
                then current_opportunity.sales_qualified_date
        end) as cross_sell_sales_qualified_date,
        min(case
            when
                current_opportunity.opportunity_type != 'New Business' and previous_opportunity.account_id is null
                and current_opportunity.stage_name = 'Closed Won'
                then current_opportunity.opportunity_close_date
        end) as cross_sell_closed_won_date
    from
        account_opportunities as current_opportunity
        left join account_opportunities as previous_opportunity
            on
                current_opportunity.account_id = previous_opportunity.account_id
                and current_opportunity.opportunity_close_date > previous_opportunity.opportunity_close_date
                and current_opportunity.primary_product_code = previous_opportunity.primary_product_code
                and previous_opportunity.stage_name = 'Closed Won'

    group by 1, 2, 3
),

unioned as (
    select * from account_products
    union all
    select * from account_opportunities_aggregated
),

-- Aggregate to account + product, to get prospecting and sales metrics on the same row
final as (
    select
        {{ dbt_utils.generate_surrogate_key(['account_id', 'primary_product_code', 'business_unit']) }} as account_product_id,
        account_id,
        primary_product_code,
        business_unit,
        min(marketing_qualified_date) as marketing_qualified_date,
        min(sales_ready_date) as sales_ready_date,
        min(sales_working_date) as sales_working_date,
        min(new_business_sales_qualified_date) as new_business_sales_qualified_date,
        min(new_business_closed_won_date) as new_business_closed_won_date,
        min(upsell_sales_qualified_date) as upsell_sales_qualified_date,
        min(upsell_closed_won_date) as upsell_closed_won_date,
        min(cross_sell_sales_qualified_date) as cross_sell_sales_qualified_date,
        min(cross_sell_closed_won_date) as cross_sell_closed_won_date
    from
        unioned
    group by 1, 2, 3, 4
)

select * from final
