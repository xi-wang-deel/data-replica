{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}

with leads as (
    select *
    from {{ ref('stg_salesforce_leads') }}
),

contacts as (
    select *
    from {{ ref('stg_salesforce_contacts') }}
    ),

lead_contact as (
    select
        -- IDs
        c.contact_id,
        l.lead_id,
        coalesce(c.hubspot_id, l.hubspot_id) as hubspot_id,
        coalesce(c.owner_id, l.owner_id) as owner_id,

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

        -- Status Change Timestamps
        l.created_at as lead_created_at,
        c.created_at as contact_created_at,
        coalesce(c.marketing_engaged_at, l.marketing_engaged_at) as marketing_engaged_at,
        coalesce(c.marketing_qualified_at, l.marketing_qualified_at) as marketing_qualified_at,
        coalesce(c.sales_accepted_at, l.sales_accepted_at) as sales_accepted_at,
        coalesce(c.first_demo_at, l.first_demo_at) as first_demo_at,
        coalesce(c.nurtured_at, l.nurtured_at) as nurtured_at,

        -- Ints
        coalesce(c.num_scheduled_demos, l.num_scheduled_demos) num_scheduled_demos,
        coalesce(c.num_completed_demos, l.num_completed_demos) num_completed_demos,

        -- Company Info
        l.industry,
        coalesce(c.country_name, l.country_name) as country_name,
        l.company,
        l.website,
        coalesce(c.company_size, l.company_size) as company_size

    from contacts c
        full outer join leads l on c.contact_id = l.contact_id
)

select {{ dbt_utils.surrogate_key(['contact_id', 'lead_id']) }} as prospect_id,
    *,
    case when coalesce(lead_created_at::timestamp, current_timestamp) < contact_created_at
        then lead_created_at
        else contact_created_at
    end as prospect_created_at,
    case when lead_source in ('Inbound-Deel website', 'Inbound-Partnerships', 'Inbound-Self Signup', 'Inbound-Intercom',
        'Inbound-Webinar', 'Inbound-Event', 'Inbound - Webinar', 'Inbound - Event', 'Inbound-LinkedIn',
        'Inbound-In-App', 'Inbound-G2', 'Inbound-Lead Buy', 'Inbound-Tradeshow', 'Inbound-Roots-Website',
        'Inbound-maimai', 'Inbound-itjuzi') then 'Inbound'
        else 'Outbound'
    end as lead_type
    from lead_contact
    qualify row_number() over (partition by contact_id, lead_id order by prospect_created_at) = 1