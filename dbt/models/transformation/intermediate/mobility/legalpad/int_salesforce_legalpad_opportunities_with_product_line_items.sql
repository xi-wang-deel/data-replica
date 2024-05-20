-- int_salesforce_legalpad_opportunities_with_product_line_items.sql

{{
  config(
    materialized = 'view',
    schema = 'sales_legalpad',
    unique_key = 'opportunity_line_item_id',
    tags = ['legalpad']
  )
}}

with stg_salesforce_opportunitylineitem as (
    select *
    from {{ ref("stg_salesforce_legalpad__opportunitylineitem") }}
),

stg_salesforce_opportunity as (
    select *
    from {{ ref("stg_salesforce_legalpad__opportunity") }}
),

base_salesforce_products_pricebook as (
    select *
    from {{ ref("int_salesforce_legalpad_products_pricebook") }}
    where is_active = true
),

stg_salesforce_user as (
    select
        stg_salesforce_legalpad__user.user_id,
        stg_salesforce_legalpad__user.name
    from {{ ref("stg_salesforce_legalpad__user") }}
),

join_opplineitems_with_opps_and_opp_owner as (
    select
        stg_salesforce_opportunitylineitem.opportunity_line_item_id,
        stg_salesforce_opportunity.opportunity_id,
        stg_salesforce_opportunitylineitem.name as line_item_name,
        stg_salesforce_opportunity.name as opportunity_name,
        stg_salesforce_opportunity.is_won,
        stg_salesforce_opportunity.is_closed,
        stg_salesforce_opportunity.close_date,
        stg_salesforce_opportunity.stage_name,
        stg_salesforce_user.name as owner_name,
        stg_salesforce_opportunity.created_date as opp_created_date,
        stg_salesforce_opportunity.probability,
        stg_salesforce_opportunity.record_type_id,
        stg_salesforce_opportunity.forecast_category,
        stg_salesforce_opportunitylineitem.quantity,
        stg_salesforce_opportunitylineitem.list_price,
        stg_salesforce_opportunitylineitem.unit_price,
        stg_salesforce_opportunitylineitem.product_2_id,
        stg_salesforce_opportunitylineitem.total_price,
        stg_salesforce_opportunitylineitem.product_family_c,
        stg_salesforce_opportunitylineitem.created_date as opplineitem_created_date
    from
        stg_salesforce_opportunitylineitem
        left join stg_salesforce_opportunity
            on stg_salesforce_opportunitylineitem.opportunity_id = stg_salesforce_opportunity.opportunity_id
        left join stg_salesforce_user
            on stg_salesforce_opportunity.owner_id = stg_salesforce_user.user_id
),

join_products_to_previous_cte as (
    select
        join_opplineitems_with_opps_and_opp_owner.opportunity_line_item_id,
        join_opplineitems_with_opps_and_opp_owner.opportunity_id,
        join_opplineitems_with_opps_and_opp_owner.opportunity_name,
        join_opplineitems_with_opps_and_opp_owner.line_item_name,
        base_salesforce_products_pricebook.product_name,
        base_salesforce_products_pricebook.product_type,
        join_opplineitems_with_opps_and_opp_owner.quantity,
        join_opplineitems_with_opps_and_opp_owner.list_price,
        join_opplineitems_with_opps_and_opp_owner.unit_price,
        join_opplineitems_with_opps_and_opp_owner.total_price,
        join_opplineitems_with_opps_and_opp_owner.probability,
        join_opplineitems_with_opps_and_opp_owner.close_date,
        join_opplineitems_with_opps_and_opp_owner.stage_name as stage,
        join_opplineitems_with_opps_and_opp_owner.owner_name,
        join_opplineitems_with_opps_and_opp_owner.product_2_id,
        base_salesforce_products_pricebook.product_2_id as pricebook_product_id,
        join_opplineitems_with_opps_and_opp_owner.opplineitem_created_date
    from
        join_opplineitems_with_opps_and_opp_owner
        left join base_salesforce_products_pricebook
            on join_opplineitems_with_opps_and_opp_owner.product_2_id = base_salesforce_products_pricebook.product_2_id
)

select distinct *
from join_products_to_previous_cte
