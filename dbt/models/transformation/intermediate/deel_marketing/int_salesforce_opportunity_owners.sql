{{ config(
    schema = 'marketing',
    materialized = 'incremental',
    unique_key = 'opportunity_id',
    tags = ['salesforce'],
    full_refresh = false
) }}

with opportunities as (
    select *
    from {{ ref('stg_salesforce_deel__opportunities') }}

    {% if is_incremental() %}
    where opportunity_created_at > (select max(opportunity_created_at) from {{ this }})
    {% endif %}
),

users as (
    select *
    from {{ ref('int_salesforce_users_daily') }}
    where partition_date = current_date
    qualify row_number() over (partition by email order by user_last_modified_at desc) = 1
)

select
    opportunities.opportunity_id,
    opportunities.opportunity_created_at,
    owners.user_id as opportunity_owner_id,
    owners.name as opportunity_owner_name,
    owners.title as opportunity_owner_title,
    owners.country as opportunity_owner_country,
    owners.region as opportunity_owner_region,
    owners.sub_region as opportunity_owner_sub_region,
    owners.segment as opportunity_owner_segment,
    owners.team as opportunity_owner_team,
    owners.sales_lead as opportunity_owner_sales_lead,
    owners.manager as opportunity_owner_manager,
    sdr_owners.user_id as opportunity_sdr_owner_id,
    sdr_owners.name as opportunity_sdr_owner_name,
    sdr_owners.title as opportunity_sdr_owner_title,
    sdr_owners.country as opportunity_sdr_owner_country,
    sdr_owners.region as opportunity_sdr_owner_region,
    sdr_owners.sub_region as opportunity_sdr_owner_sub_region,
    sdr_owners.segment as opportunity_sdr_owner_segment,
    sdr_owners.team as opportunity_sdr_owner_team,
    sdr_owners.sales_lead as opportunity_sdr_owner_sales_lead,
    sdr_owners.manager as opportunity_sdr_owner_manager,
    owners.role as opportunity_owner_role,
    owners.seniority_level as opportunity_owner_seniority_level,
    owners.is_manager as opportunity_owner_is_manager,
    owners.products as opportunity_owner_products,
    owners.region_tier as opportunity_owner_region_tier,
    owners.deel_department as opportunity_owner_deel_department,
    sdr_owners.role as opportunity_sdr_owner_role,
    sdr_owners.seniority_level as opportunity_sdr_owner_seniority_level,
    sdr_owners.is_manager as opportunity_sdr_owner_is_manager,
    sdr_owners.products as opportunity_sdr_owner_products,
    sdr_owners.region_tier as opportunity_sdr_owner_region_tier,
    sdr_owners.deel_department as opportunity_sdr_owner_deel_department
from opportunities
    left join users owners
        on opportunities.opportunity_owner_id = owners.user_id
    left join users sdr_owners
        on opportunities.opportunity_sdr_owner_id = sdr_owners.user_id
