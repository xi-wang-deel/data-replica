-- int_salesforce_opportunities.sql

{{ config(
    schema = "marketing",
    materialized = "table",
    tags = ["salesforce"]
) }}

with opportunities as (
    select * from {{ ref('stg_salesforce_deel__opportunities') }}
),

opportunity_line_items as (
    select
        opportunity_id,
        sum(case when product_code = 'IC' then line_item_quantity end) as ic_quantity,
        sum(case when product_code = 'EOR' then line_item_quantity end) as eor_quantity,
        sum(case when product_code = 'GP' then line_item_quantity end) as gp_quantity,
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
    opportunities.opportunity_lead_source,
    opportunities.forecasting_category,
    opportunity_line_items.product_code_list,
    opportunities.onboarding_journey_types,

    -- Booleans
    opportunities.is_won,
    opportunity_contact_roles.opportunity_id is not null as is_created_from_prospect,

    -- Numeric
    opportunity_line_items.eor_quantity,
    opportunity_line_items.ic_quantity,
    opportunity_line_items.gp_quantity,
    opportunity_line_items.shd_quantity,
    opportunity_line_items.dhr_quantity,
    opportunities.expected_mrr,
    opportunity_revenue.total_arr_forecast,
    opportunity_revenue.open_pipeline,
    opportunity_revenue.closed_won_arr_forecast,
    opportunity_revenue.closed_lost_arr_forecast,
    opportunity_revenue.realized_revenue,
    opportunities.how_do_they_hire_manage_employees_populated
    + opportunities.what_are_their_main_challenges_populated
    + opportunities.what_is_the_prospects_timeline_populated
    + opportunities.pre_qualification_notes_populated
    + opportunities.first_demo_date_populated as num_pre_qualification_fields_populated,

    -- Dates
    opportunities.first_demo_date,
    opportunities.sales_qualified_date,
    opportunities.opportunity_close_date,
    case
        when opportunities.stage_name = 'Closed Won'
            then opportunities.opportunity_close_date
    end as closed_won_date,

    -- Timestamps
    opportunities.opportunity_created_at

from opportunities
    left join opportunity_contact_roles
        on opportunities.opportunity_id = opportunity_contact_roles.opportunity_id
    left join opportunity_line_items
        on opportunities.opportunity_id = opportunity_line_items.opportunity_id
    left join opportunity_revenue
        on opportunities.opportunity_id = opportunity_revenue.opportunity_id
