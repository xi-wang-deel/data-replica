-- int_deel_it_organization_pursuits

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with leads as (

    select
        lead_id,
        created_date,
        opportunity_id,
        organization_id,
        row_number() over (
            partition by organization_id
            order by created_at desc
        ) as lead_org_seq_desc
    from {{ ref('int_deel_it_leads') }}

),

opportunities as (

    select
        id,
        is_won,
        organization_id,
        created_date
    from {{ ref('int_deel_it_opportunities') }}

),

won_opportunities as (

    select
        id,
        organization_id,
        created_date
    from opportunities
    where is_won

),

is_self_service_orgs as (

    select
        organization_id,
        platform_tier in (
            'org_based_free',
            'org_based_trial'
        ) as is_self_service
    from {{ ref('stg_deel_it_public__platform_tier_configs') }}

),

is_partner_api_orgs as (

    select
        organization_id,
        (
            customer_acquisition_channel_l1 = 'Partner (API)'
        ) as is_partner_api
    from {{ ref('int_deel_it_organizations_acquisition_channel') }}

),

organizations as (

    select
        orgs.id,
        orgs.created_at,
        coalesce(is_self_service_orgs.is_self_service, false) as is_self_service,
        coalesce(is_partner_api_orgs.is_partner_api, false) as is_partner_api
    from {{ ref('stg_deel_it_public__organizations') }} as orgs
        left join is_self_service_orgs
            on orgs.id = is_self_service_orgs.organization_id
        left join is_partner_api_orgs
            on orgs.id = is_partner_api_orgs.organization_id

),

/**
If an org has a won opportunity linked to a lead, use the lead created_at
If an org has a won opportunity without a linked lead, use the most recent lead prior to opportunity creation
If an org has a non won opportunity with a linked lead, use the lead created_at
if an org has a non won opportunity without a linked lead, use the most recent lead prior to the opportunities creation
**/
final as (

    select
        organizations.id as organization_id,
        organizations.is_partner_api,
        organizations.is_self_service,
        organizations.created_at,
        min(
            coalesce(
                won_leads.created_date,
                won_opportunities.created_date,
                leads.created_date,
                opportunities.created_date,
                orphaned_leads.created_date
            )
        ) as pursuit_started_date
    from organizations
        left join won_opportunities
            on organizations.id = won_opportunities.organization_id
        left join leads as won_leads
            on won_opportunities.id = won_leads.opportunity_id
        left join opportunities
            on organizations.id = opportunities.organization_id
        left join leads
            on opportunities.id = leads.opportunity_id
        left join leads as orphaned_leads
            on
                organizations.id = orphaned_leads.organization_id
                and orphaned_leads.lead_org_seq_desc = 1
    group by all

)

select *
from final
