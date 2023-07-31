{{ config(
    schema = "marketing",
    materialized = "view",
    tags = ["salesforce"]
) }}

with leads as (
    select *
    from {{ ref('stg_salesforce_deel__leads') }}
),

contacts as (
    select *
    from {{ ref('stg_salesforce_deel__contacts') }}
),

contact_roles as (
    select *
    from {{ ref('stg_salesforce_deel__opportunity_contact_roles') }}
),

opportunities as (
    select *
    from {{ ref('stg_salesforce_deel__opportunities') }}
),

opportunity_owners as (
    select *
    from {{ ref('int_salesforce_opportunity_owners') }}
),

accounts as (
    select *
    from {{ ref('stg_salesforce_deel__accounts') }}
),

contact_opportunity as (
    select
        contact_roles.contact_id,
        opportunities.*,
        case when opportunities.stage_name = 'Closed Won' then 2
            when opportunities.sales_qualified_date is not null then 1
            else 0
        end as priority,
        case when contact_roles.contact_id = opportunities.opportunity_main_contact_id then 1 else 0 end as main_contact
    from contact_roles
        join opportunities
            on contact_roles.opportunity_id = opportunities.opportunity_id
    qualify row_number() over (partition by contact_roles.contact_id
                               order by priority desc, main_contact desc, opportunities.opportunity_created_at asc) = 1
),

lead_contact as (
    select
        -- IDs
        c.contact_id,
        l.lead_id,
        co.account_id,
        a.organization_id,
        coalesce(c.hubspot_id, l.hubspot_id) as hubspot_id,
        coalesce(c.owner_id, l.owner_id) as owner_id,
        coalesce(c.heap_id, l.heap_id) as heap_id,

        -- Lead / Contact Info
        coalesce(c.email, l.email) as email,
        coalesce(c.name, l.name) as name,
        coalesce(c.title, l.title) as title,
        coalesce(c.phone, l.phone) as phone,
        coalesce(c.lead_source, l.lead_source) as lead_source,
        coalesce(c.lead_source_details, l.lead_source_details) as lead_source_details,
        coalesce(c.partner_lead_source, l.partner_lead_source) as partner_lead_source,
        coalesce(c.inbound_product_interest, l.inbound_product_interest) as inbound_product_interest,
        coalesce(c.status, l.status) as status,
        coalesce(c.sub_status, l.sub_status) as sub_status,
        coalesce(c.status_details, l.status_details) as status_details,
        c.is_no_show,

        -- Opportunity Info
        co.opportunity_type,
        co.is_won,
        co.lost_reason,
        co.lost_sub_reason,
        co.num_expected_ic,
        co.num_expected_eor,

        -- Ints
        coalesce(c.num_scheduled_demos, l.num_scheduled_demos) as num_scheduled_demos,
        coalesce(c.num_completed_demos, l.num_completed_demos) as num_completed_demos,

        -- Company Info
        l.industry,
        coalesce(c.country_name, l.country_name) as prospect_country_name,
        l.company as prospect_company,
        l.website as prospect_website,
        coalesce(c.company_size, l.company_size) as prospect_company_size,

        -- Opportunity Owner Info
        oo.opportunity_owner_id,
        oo.opportunity_owner_name,
        oo.opportunity_owner_title,
        oo.opportunity_owner_country,
        oo.opportunity_owner_region,
        oo.opportunity_owner_sub_region,
        oo.opportunity_owner_segment,
        oo.opportunity_owner_team,
        oo.opportunity_owner_sales_lead,

        -- Opportunity SDR Owner Info
        oo.opportunity_sdr_owner_id,
        oo.opportunity_sdr_owner_name,
        oo.opportunity_sdr_owner_title,
        oo.opportunity_sdr_owner_country,
        oo.opportunity_sdr_owner_region,
        oo.opportunity_sdr_owner_sub_region,
        oo.opportunity_sdr_owner_segment,
        oo.opportunity_sdr_owner_team,
        oo.opportunity_sdr_owner_sales_lead,

        -- Status Change Timestamps
        l.lead_created_at,
        c.contact_created_at,
        coalesce(c.marketing_engaged_date, l.marketing_engaged_date) as marketing_engaged_date,
        coalesce(c.marketing_qualified_at, l.marketing_qualified_at) as marketing_qualified_at,
        coalesce(c.sales_working_at, l.sales_working_at) as sales_working_at,
        coalesce(c.first_demo_date, l.first_demo_date) as first_demo_date,
        coalesce(c.nurtured_at, l.nurtured_at) as nurtured_at,
        co.opportunity_created_at,
        co.sales_qualified_date,
        co.opportunity_close_date,
        case when co.stage_name = 'Closed Won' then co.opportunity_close_date end as closed_won_date

    from contacts c

        full outer join leads l
            on c.contact_id = l.contact_id

        left join contact_opportunity co
            on c.contact_id = co.contact_id

        left join opportunity_owners oo
            on co.opportunity_id = oo.opportunity_id

        left join accounts a
            on co.account_id = a.account_id
)

select
    {{ dbt_utils.surrogate_key(['contact_id', 'lead_id']) }} as prospect_id,
    *,
    least(coalesce(cast(lead_created_at as timestamp), current_timestamp),
          coalesce(cast(contact_created_at as timestamp), current_timestamp)
          ) as prospect_created_at,
    case when lead_source like 'Inbound%' then 'Inbound'
        when lead_source like 'Outbound%' then 'Outbound'
        when lead_source like 'Referral%' then 'Referral'
        else 'Other'
    end as lead_source_type
from lead_contact
qualify row_number() over (partition by coalesce(contact_id, lead_id)
                           order by coalesce(lead_created_at, contact_created_at)) = 1
