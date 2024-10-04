-- int_salesforce_prospects

{{ config(
    schema = 'salesforce',
    materialized = "view",
    tags = ["salesforce"]
) }}

with leads as (
    select *
    from {{ ref('stg_salesforce_deel__leads') }}
),

contacts as (
    select *
    from {{ ref('base_salesforce_deel__contacts') }}
),

contact_roles as (
    select *
    from {{ ref('stg_salesforce_deel__opportunity_contact_roles') }}
),

opportunities as (
    select *
    from {{ ref('stg_salesforce_deel__opportunities') }}
),

demandbase_abm_account as (
    select * from {{ ref('demandbase_abm_account_ids') }}
),
/*Deadline to remove this temporary solution in 4 weeks (12.07.2024). This data should become available directly in Salesforce or by Demandbase data imports.*/

contact_opportunity as (
    select
        contact_roles.contact_id,
        opportunities.*,
        case
            when opportunities.stage_name = 'Closed Won' then 2
            when opportunities.sales_qualified_date is not null then 1
            else 0
        end as priority,
        case when contact_roles.contact_id = opportunities.opportunity_main_contact_id then 1 else 0 end as main_contact
    from
        contact_roles
        inner join opportunities
            on contact_roles.opportunity_id = opportunities.opportunity_id
    qualify row_number() over (
        partition by contact_roles.contact_id
        order by priority desc, main_contact desc, opportunities.opportunity_created_at asc
    ) = 1
),

lead_contact as (
    select
        -- IDs
        contacts.contact_id,
        leads.lead_id,
        contacts.account_id,
        contact_opportunity.opportunity_id,
        coalesce(contacts.hubspot_id, leads.hubspot_id) as hubspot_id,
        coalesce(contacts.owner_id, leads.owner_id) as prospect_owner_id,
        coalesce(contacts.contact_sdr_owner_id, leads.lead_sdr_owner_id) as prospect_sdr_owner_id,
        coalesce(contacts.qualifying_sdr_id, leads.qualifying_sdr_id) as prospect_qualifying_sdr_id,
        coalesce(contacts.heap_id, leads.heap_id) as heap_id,
        coalesce(contacts.amplitude_device_id, leads.amplitude_device_id) as amplitude_device_id,
        coalesce(contacts.amplitude_session_id, leads.amplitude_session_id) as amplitude_session_id,

        -- Strings
        coalesce(contacts.email, leads.email) as prospect_email,
        coalesce(contacts.name, leads.name) as prospect_name,
        coalesce(contacts.title, leads.title) as prospect_title,
        coalesce(contacts.phone, leads.phone) as prospect_phone_number,
        coalesce(contacts.lead_source, leads.lead_source) as lead_source,
        coalesce(contacts.lead_source_category, leads.lead_source_category) as lead_source_category,
        coalesce(contacts.lead_source_details, leads.lead_source_details) as lead_source_details,
        coalesce(contacts.lead_source_assets, leads.lead_source_assets) as lead_source_assets,
        coalesce(contacts.organic_lead_source, leads.organic_lead_source) as organic_lead_source,
        coalesce(contacts.partner_lead_source, leads.partner_lead_source) as partner_lead_source,
        coalesce(contacts.products_of_interest, leads.products_of_interest) as products_of_interest,
        coalesce(contacts.status, leads.status) as prospect_status,
        coalesce(contacts.sub_status, leads.sub_status) as prospect_sub_status,
        coalesce(contacts.status_details, leads.status_details) as prospect_status_details,
        contact_opportunity.opportunity_type,
        coalesce(contacts.account_industry, leads.industry) as prospect_company_industry,
        coalesce(contacts.country_name, leads.country_name) as prospect_country_name,
        coalesce(contacts.account_name, leads.company) as prospect_company,
        coalesce(contacts.account_website, leads.website) as prospect_company_website,
        coalesce(contacts.frontier_score, leads.frontier_score) as prospect_frontier_score,
        coalesce(contacts.mql_reason, leads.mql_reason) as mql_reason,
        coalesce(contacts.mql_reason_details, leads.mql_reason_details) as mql_reason_details,
        contacts.bda_account_status,

        -- Numerics
        coalesce(contacts.num_scheduled_demos, leads.num_scheduled_demos) as num_scheduled_demos,
        coalesce(contacts.num_completed_demos, leads.num_completed_demos) as num_completed_demos,
        coalesce(contacts.contact_company_size, leads.lead_company_size) as prospect_company_size,
        coalesce(contacts.contact_company_size_segment, leads.lead_company_size_segment) as prospect_company_size_segment,

        -- Booleans
        contact_opportunity.is_won,
        contacts.is_no_show,
        coalesce(demandbase_abm_account.is_paid_abm, false) as is_demandbase_paid_abm_account,
        coalesce(demandbase_abm_account.is_lifecycle_abm, false) as is_demandbase_lifecycle_abm_account,
        coalesce(contacts.is_email_valid, leads.is_email_valid) as is_email_valid,
        coalesce(contacts.email_validation_detail, leads.email_validation_detail) as email_validation_detail,

        -- Dates
        coalesce(contacts.last_activity_date, leads.last_activity_date) as last_activity_date,
        coalesce(contacts.marketing_engaged_date, leads.marketing_engaged_date) as marketing_engaged_date,
        coalesce(contacts.first_demo_occurred_date, leads.first_demo_occurred_date) as first_demo_occurred_date,
        coalesce(contacts.sales_ready_date, leads.sales_ready_date) as sales_ready_date,
        contact_opportunity.qualified_meeting_date,
        contact_opportunity.sales_qualified_date,
        contact_opportunity.opportunity_close_date,
        case
            when contact_opportunity.stage_name = 'Closed Won'
                then contact_opportunity.opportunity_close_date
        end as closed_won_date,

        -- Timestamps
        leads.lead_created_at,
        contacts.contact_created_at,
        coalesce(contacts.marketing_qualified_at, leads.marketing_qualified_at) as marketing_qualified_at,
        coalesce(contacts.sales_working_at, leads.sales_working_at) as sales_working_at,
        coalesce(contacts.nurtured_at, leads.nurtured_at) as nurtured_at,
        contact_opportunity.opportunity_created_at

    from contacts

        full outer join leads
            on contacts.contact_id = leads.contact_id

        left join contact_opportunity
            on contacts.contact_id = contact_opportunity.contact_id

        left join demandbase_abm_account
            on contacts.account_id = demandbase_abm_account.account_id
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['contact_id', 'lead_id']) }} as prospect_id,
        *,
        least(
            coalesce(cast(lead_created_at as timestamp), current_timestamp),
            coalesce(cast(contact_created_at as timestamp), current_timestamp)
        ) as prospect_created_at
    from lead_contact
    qualify row_number() over (
        partition by coalesce(contact_id, lead_id)
        order by coalesce(lead_created_at, contact_created_at)
    ) = 1

)

select * from final
