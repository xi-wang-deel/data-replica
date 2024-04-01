-- int_salesforce_opportunities.sql

{{ config(
    schema = "marketing",
    materialized = "table",
    tags = ["salesforce"]
) }}

with opportunities as (
    select
        *,
        opportunity_type in ('New Business', 'PAYGO - New Business') as is_new_business
    from {{ ref('stg_salesforce_deel__opportunities') }}
),

opportunity_line_items as (
    select
        opportunity_id,
        min(first_invoice_date) as first_invoice_date,
        sum(coalesce(expected_mrr, 0)) > 5000 as is_big_deal_size,
        sum(case when product_code = 'IC' then line_item_quantity end) as ic_quantity,
        sum(case when product_code = 'EOR' then line_item_quantity end) as eor_quantity,
        sum(case when product_code like 'GP%' then line_item_quantity end) as gp_quantity,
        sum(case when product_code = 'SHD' then line_item_quantity end) as shd_quantity,
        sum(case when product_code = 'DHR' then line_item_quantity end) as dhr_quantity,
        listagg(distinct product_code, ' | ') within group (order by product_code) as product_code_list
    from {{ ref('stg_salesforce_deel__opportunity_line_items') }}
    group by 1
),

opportunity_contact_roles as (
    select distinct opportunity_id from {{ ref('stg_salesforce_deel__opportunity_contact_roles') }}
),

opportunity_revenue as (
    select * from {{ ref('int_salesforce_opportunity_revenue') }}
),

sqo_to_closed_won as (
    select
        opportunities.opportunity_close_date,
        opportunity_line_items.is_big_deal_size,
        opportunities.is_new_business,
        sum(opportunity_revenue.pipeline_arr_generated) as sqo_arr,
        sum(opportunity_revenue.closed_won_arr_forecast) as closed_won_arr,
        sum(sqo_arr) over (
            partition by
                opportunity_line_items.is_big_deal_size,
                opportunities.is_new_business
            order by
                opportunities.opportunity_close_date
            rows between 31 preceding and 1 preceding
        ) as sqo_last_month,
        sum(closed_won_arr) over (
            partition by
                opportunity_line_items.is_big_deal_size,
                opportunities.is_new_business
            order by
                opportunities.opportunity_close_date
            rows between 31 preceding and 1 preceding
        ) as closed_won_arr_last_month,
        1.0 * closed_won_arr_last_month / nullif(sqo_last_month, 0) as sqo_closed_won_ratio_last_month
    from
        opportunity_revenue
        inner join opportunities
            on opportunity_revenue.opportunity_id = opportunities.opportunity_id
        inner join opportunity_line_items
            on opportunity_revenue.opportunity_id = opportunity_line_items.opportunity_id
    where opportunities.stage_name in ('Closed Won', 'Closed Lost')
    group by 1, 2, 3
)

select
    -- IDs
    opportunities.opportunity_id,
    opportunities.opportunity_owner_id,
    opportunities.opportunity_sdr_owner_id,
    opportunities.opportunity_main_contact_id,
    opportunities.opportunity_main_poc_contact_id,
    opportunities.account_id,

    -- Strings
    opportunities.opportunity_name,
    opportunities.opportunity_type,
    opportunities.stage_name,
    opportunities.stage_name_ordered,
    opportunities.lost_reason,
    opportunities.lost_sub_reason,
    opportunities.loss_detail,
    opportunities.competitor_detail,
    opportunities.competitor,
    opportunities.partner_lead_source,
    opportunities.opportunity_lead_source,
    opportunities.opportunity_lead_source_category,
    opportunities.forecasting_category,
    opportunity_line_items.product_code_list,
    opportunities.onboarding_journey_types,
    opportunities.main_value,
    opportunities.main_challenge,
    opportunities.qualifying_source_type,
    opportunities.qualifying_source_category,
    opportunities.loss_stage,

    -- Booleans
    opportunities.is_won,
    opportunities.is_no_show,
    opportunities.order_form,
    opportunity_contact_roles.opportunity_id is not null as is_created_from_prospect,

    -- Numeric
    opportunity_line_items.eor_quantity,
    opportunity_line_items.ic_quantity,
    opportunity_line_items.gp_quantity,
    opportunity_line_items.shd_quantity,
    opportunity_line_items.dhr_quantity,
    opportunities.expected_mrr,
    opportunity_revenue.pipeline_arr_generated,
    opportunity_revenue.pipeline_arr_open,
    opportunity_revenue.closed_won_arr_forecast,
    opportunity_revenue.closed_lost_arr_forecast,
    opportunity_revenue.realized_revenue,
    sqo_to_closed_won.sqo_closed_won_ratio_last_month
    * opportunity_revenue.pipeline_arr_generated as estimated_sqo_arr_forecast,
    opportunities.num_days_since_last_stage_change,
    case
        when opportunities.stage_name = 'Sales Qualified' then 0.05
        when opportunities.stage_name = 'Evaluation' then 0.1
        when opportunities.stage_name = 'Proposal \ Negotiation' then 0.5
        when opportunities.stage_name = 'Mutual Agreement' then 0.75
        when opportunities.stage_name = 'Onboarding' then 0.9
        else 0.0
    end as win_probability,

    -- Dates
    opportunities.first_demo_date,
    opportunities.sales_qualified_date,
    opportunities.opportunity_close_date,
    case
        when opportunities.stage_name = 'Closed Won'
            then opportunities.opportunity_close_date
    end as closed_won_date,
    opportunity_line_items.first_invoice_date,

    -- Timestamps
    opportunities.opportunity_created_at

from opportunities
    left join opportunity_contact_roles
        on opportunities.opportunity_id = opportunity_contact_roles.opportunity_id
    left join opportunity_line_items
        on opportunities.opportunity_id = opportunity_line_items.opportunity_id
    left join opportunity_revenue
        on opportunities.opportunity_id = opportunity_revenue.opportunity_id
    left join sqo_to_closed_won
        on
            opportunities.sales_qualified_date = sqo_to_closed_won.opportunity_close_date
            and opportunity_line_items.is_big_deal_size = sqo_to_closed_won.is_big_deal_size
            and opportunities.is_new_business = sqo_to_closed_won.is_new_business
