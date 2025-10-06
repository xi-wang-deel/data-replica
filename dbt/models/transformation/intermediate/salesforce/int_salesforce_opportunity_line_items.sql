-- int_salesforce_opportunity_line_items.sql

{{ config(
    schema = 'salesforce',
    materialized = 'table',
    tags = ['salesforce']
) }}

with line_items as (
    select * from {{ ref('stg_salesforce_deel__opportunity_line_items') }}
),

quote_line_items as (
    select *
    from {{ ref('stg_salesforce_deel__quote_line_items') }}
    qualify row_number() over (partition by opportunity_line_item_id order by quote_line_item_created_at asc) = 1
),

product_codes as (
    select
        product_code,
        product_name
    from {{ ref('stg_salesforce_deel__product_info') }}
    qualify row_number() over (partition by product_code order by product_last_modified_date desc) = 1
),

business_units as (
    select * from {{ ref('stg_seeds_business_units_product_code_mapping') }}
),

opportunities as (
    select * from {{ ref('stg_salesforce_deel__opportunities') }}
),

opportunity_qualifying_source_category as (
    select * from {{ ref('int_salesforce_opportunity_qualifying_source_category') }}
),

opportunity_types_gtm as (
    select * from {{ ref('int_salesforce_opportunity_type_gtm') }}
),

opportunity_owner as (
    select
        user_id,
        region,
        sub_region,
        segment,
        sub_segment
    from {{ ref('stg_salesforce_deel__users') }}
),

account_opportunities as (
    select
        opportunities.opportunity_id,
        opportunities.account_id,
        business_units.primary_product_code,
        business_units.business_unit,
        opportunities.opportunity_type,
        -- Boolean set to True if the account has had any previous opportunity including the same product
        max(opportunities.stage_name = 'Closed Won') over (
            partition by opportunities.account_id, business_units.primary_product_code
            order by opportunities.opportunity_close_date
            rows between unbounded preceding and 1 preceding
        ) as has_previous_won_opp
    from
        opportunities
        left join line_items
            on opportunities.opportunity_id = line_items.opportunity_id
        left join business_units
            on line_items.product_code = business_units.domain_product_name
),

lifecycle_opportunity_types as (
    select
        opportunity_id,
        account_id,
        primary_product_code,
        business_unit,
        -- Aggregate to ensure one row for each opportunity (due to how these are marked an opp can be both Upsell and
        -- Cross-sell in rare situations)
        min(case
            when opportunity_type = 'New Business' then 'New Business'
            when has_previous_won_opp then 'Expansion'
            else 'Cross-Sell'
        end) as lifecycle_opportunity_line_item_type
    from account_opportunities
    group by 1, 2, 3, 4
),

final as (
    select
        -- IDs
        line_items.opportunity_id,
        line_items.line_item_id,
        lifecycle_opportunity_types.account_id,

        -- Strings
        opportunity_owner.region as opportunity_owner_region,
        opportunity_owner.sub_region as opportunity_owner_sub_region,
        opportunity_owner.segment as opportunity_owner_segment,
        opportunity_owner.sub_segment as opportunity_owner_sub_segment,
        opportunity_qualifying_source_category.qualifying_source_category,
        opportunity_qualifying_source_category.horseman as qualifying_horseman,
        line_items.product_code,
        line_items.line_item_name,
        product_codes.product_name,
        line_items.line_item_country_name,
        line_items.order_form_year,
        coalesce(business_units.business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(business_units.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        lifecycle_opportunity_types.lifecycle_opportunity_line_item_type,
        opportunity_types_gtm.opportunity_type_gtm,
        line_items.currency_code,
        line_items.entity_type,

        -- Numerics
        line_items.line_item_quantity,
        line_items.line_item_quantity_first_pay_cycle,
        line_items.line_item_unit_price,
        line_items.line_item_list_price,
        line_items.total_price,
        line_items.expected_mrr,
        line_items.one_time_revenue * 0.5 as expected_one_time_revenue,
        line_items.net_price,
        quote_line_items.discount,
        line_items.order_form_minimum_payment,
        line_items.order_form_duration,
        line_items.count_parallel_runs,
        quote_line_items.dcr_fee_percent,
        quote_line_items.dcr_fee_type,
        quote_line_items.ic_contract_type,

        -- Booleans
        rank() over (
            partition by line_items.opportunity_id, line_items.product_code
            order by date_trunc('year', line_items.order_form_start_date)
        ) = 1 as is_first_start_year,
        rank() over (
            partition by line_items.opportunity_id, line_items.product_code
            order by date_trunc('year', line_items.first_invoice_date)
        ) = 1 as is_first_invoice_year,

        -- Dates
        line_items.first_invoice_date,
        line_items.order_form_start_date,
        line_items.order_form_end_date,
        opportunities.sales_qualified_date,

        -- Timestamps
        line_items.line_item_created_at,
        line_items.line_item_last_modified_at

    from
        line_items
        left join business_units
            on line_items.product_code = business_units.domain_product_name
        left join lifecycle_opportunity_types
            on
                line_items.opportunity_id = lifecycle_opportunity_types.opportunity_id
                and business_units.primary_product_code = lifecycle_opportunity_types.primary_product_code
        left join opportunities
            on line_items.opportunity_id = opportunities.opportunity_id
        left join opportunity_qualifying_source_category
            on line_items.opportunity_id = opportunity_qualifying_source_category.opportunity_id
        left join product_codes
            on line_items.product_code = product_codes.product_code
        left join opportunity_types_gtm
            on line_items.line_item_id = opportunity_types_gtm.line_item_id
        left join opportunity_owner
            on opportunities.opportunity_owner_id = opportunity_owner.user_id
        left join quote_line_items
            on line_items.line_item_id = quote_line_items.opportunity_line_item_id
)

select * from final
