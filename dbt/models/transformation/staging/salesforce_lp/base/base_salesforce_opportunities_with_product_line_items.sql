-- base_salesforce_opportunities_with_product_line_items.sql

{{
  config(
    materialized = 'view',
    schema = 'salesforce_legalpad',
    tags = ['hourly', 'legalpad']
  )
}}

with
    stg_salesforce_opportunitylineitem as (
        select * from {{ ref("stg_legalpad_salesforce__opportunitylineitem") }}
    ),
    stg_salesforce_opportunity as (
        select * from {{ ref("stg_legalpad_salesforce__opportunity") }}
    ),
    base_salesforce_products_pricebook as (
        select *
        from {{ ref("base_salesforce_products_pricebook") }}
        where base_salesforce_products_pricebook.isactive = true
    ),
    stg_salesforce_user as (select * from {{ ref("stg_legalpad_salesforce__user") }}),
    join_opplineitems_with_opps_and_opp_owner as (
        select
            stg_salesforce_opportunitylineitem.id,
            stg_salesforce_opportunity.id as opp_id,
            stg_salesforce_opportunitylineitem.opportunityid as opp_id_2,
            stg_salesforce_opportunitylineitem.name as lineitem_name,
            stg_salesforce_opportunity.name as opp_name,
            stg_salesforce_opportunity.iswon,
            stg_salesforce_opportunity.isclosed,
            stg_salesforce_opportunity.closedate,
            stg_salesforce_opportunity.stagename,
            stg_salesforce_user.name as owner_name,
            stg_salesforce_opportunity.createddate as opp_createddate,
            stg_salesforce_opportunity.probability,
            stg_salesforce_opportunity.recordtypeid,
            stg_salesforce_opportunity.forecastcategory,
            stg_salesforce_opportunity.hasopportunitylineitem,
            stg_salesforce_opportunitylineitem.quantity,
            stg_salesforce_opportunitylineitem.listprice,
            stg_salesforce_opportunitylineitem.unitprice,
            stg_salesforce_opportunitylineitem.product2id,
            stg_salesforce_opportunitylineitem.totalprice,
            stg_salesforce_opportunitylineitem.product_duration_months__c,
            stg_salesforce_opportunitylineitem.product_family__c,
            stg_salesforce_opportunitylineitem.createddate as opplineitem_createddate
        from stg_salesforce_opportunitylineitem
        left join
            stg_salesforce_opportunity
            on stg_salesforce_opportunity.id
            = stg_salesforce_opportunitylineitem.opportunityid
        left join
            stg_salesforce_user
            on stg_salesforce_user.user_id = stg_salesforce_opportunity.ownerid
    ),
    join_products_to_previous_cte as (
        select
            join_opplineitems_with_opps_and_opp_owner.id,
            join_opplineitems_with_opps_and_opp_owner.opp_id,
            join_opplineitems_with_opps_and_opp_owner.opp_name,
            join_opplineitems_with_opps_and_opp_owner.lineitem_name,
            base_salesforce_products_pricebook.product_name,
            base_salesforce_products_pricebook.product_type,
            join_opplineitems_with_opps_and_opp_owner.quantity,
            join_opplineitems_with_opps_and_opp_owner.listprice,
            join_opplineitems_with_opps_and_opp_owner.probability,
            join_opplineitems_with_opps_and_opp_owner.closedate,
            join_opplineitems_with_opps_and_opp_owner.stagename as stage,
            join_opplineitems_with_opps_and_opp_owner.owner_name,
            join_opplineitems_with_opps_and_opp_owner.hasopportunitylineitem,
            join_opplineitems_with_opps_and_opp_owner.product2id,
            base_salesforce_products_pricebook.product2id as pricebook_product_id,
            join_opplineitems_with_opps_and_opp_owner.opplineitem_createddate
        from join_opplineitems_with_opps_and_opp_owner
        left join
            base_salesforce_products_pricebook
            on base_salesforce_products_pricebook.product2id
            = join_opplineitems_with_opps_and_opp_owner.product2id
    )
select distinct *
from join_products_to_previous_cte