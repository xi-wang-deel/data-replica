-- int_salesforce_prospects.sql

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
        coalesce(c.hubspot_id, l.hubspot_id) as hubspot_id,
        coalesce(c.owner_id, l.owner_id) as prospect_owner_id,
        coalesce(c.heap_id, l.heap_id) as heap_id,
        coalesce(c.amplitude_device_id, l.amplitude_device_id) as amplitude_device_id,
        coalesce(c.amplitude_session_id, l.amplitude_session_id) as amplitude_session_id,

        -- Strings
        coalesce(c.email, l.email) as prospect_email,
        coalesce(c.name, l.name) as prospect_name,
        coalesce(c.title, l.title) as prospect_title,
        coalesce(c.phone, l.phone) as prospect_phone_number,
        coalesce(c.lead_source, l.lead_source) as lead_source,
        coalesce(c.lead_source_details, l.lead_source_details) as lead_source_details,
        coalesce(c.lead_source_assets, l.lead_source_assets) as lead_source_assets,
        coalesce(c.partner_lead_source, l.partner_lead_source) as partner_lead_source,
        coalesce(c.inbound_product_interest, l.inbound_product_interest) as inbound_product_interest,
        coalesce(c.status, l.status) as prospect_status,
        coalesce(c.sub_status, l.sub_status) as prospect_sub_status,
        coalesce(c.status_details, l.status_details) as prospect_status_details,
        co.opportunity_type,
        l.industry as prospect_company_industry,
        coalesce(c.country_name, l.country_name) as prospect_country_name,
        l.company as prospect_company,
        l.website as prospect_company_website,

        -- Numerics
        coalesce(c.num_scheduled_demos, l.num_scheduled_demos) as num_scheduled_demos,
        coalesce(c.num_completed_demos, l.num_completed_demos) as num_completed_demos,
        coalesce(c.contact_company_size, l.lead_company_size) as prospect_company_size,

        -- Booleans
        co.is_won,
        c.is_no_show,

        -- Dates
        coalesce(c.marketing_engaged_date, l.marketing_engaged_date) as marketing_engaged_date,
        coalesce(c.first_demo_date, l.first_demo_date) as first_demo_date,
        co.sales_qualified_date,
        co.opportunity_close_date,
        case when co.stage_name = 'Closed Won' then co.opportunity_close_date end as closed_won_date,

        -- Timestamps
        l.lead_created_at,
        c.contact_created_at,
        coalesce(c.marketing_qualified_at, l.marketing_qualified_at) as marketing_qualified_at,
        coalesce(c.sales_working_at, l.sales_working_at) as sales_working_at,
        coalesce(c.nurtured_at, l.nurtured_at) as nurtured_at,
        co.opportunity_created_at

    from contacts c

        full outer join leads l
            on c.contact_id = l.contact_id

        left join contact_opportunity co
            on c.contact_id = co.contact_id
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
