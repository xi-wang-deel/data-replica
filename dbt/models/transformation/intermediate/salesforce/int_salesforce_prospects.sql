-- int_salesforce_prospects

{{ config(
    schema = 'salesforce',
    materialized = 'table',
    tags = ['salesforce']
) }}

with leads as (
    select * from {{ ref('stg_salesforce_deel__leads') }}
),

contacts as (
    select * from {{ ref('base_salesforce_deel__contacts') }}
),

contact_roles as (
    select * from {{ ref('stg_salesforce_deel__opportunity_contact_roles') }}
),

opportunities as (
    select * from {{ ref('stg_salesforce_deel__opportunities') }}
),

users as (
    select * from {{ ref('stg_salesforce_deel__users') }}
),

account_users as (
    select * from {{ ref('int_account_user_enriched') }}
    qualify row_number() over (partition by contact_id order by account_user_created_at) = 1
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

marketing_programs as (
    select * from {{ ref('int_marketing_programs') }}
),

marketing_campaigns as (
    select
        *,
        /* The logic to determine if a campaign is a searchbrand campaign is unreliable due to ID-like utm_campaign from Salesforce.
           Creating marketing_program_adjusted just to enable join with Salesforce data, with corrections to be applied later.
        */
        iff(marketing_program = 'paid_brand_search', 'paid_search', marketing_program) as marketing_program_adjusted
    from {{ ref('int_tmp_marketing_campaigns') }}
),

lead_contact as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['contacts.contact_id', 'leads.lead_id']) }} as prospect_id,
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
        coalesce(contacts.hashed_email_id, leads.hashed_email_id) as hashed_email_id,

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
        coalesce(contacts.country_code, leads.country_code) as prospect_country_code,
        coalesce(contacts.account_name, leads.company) as prospect_company,
        coalesce(contacts.account_website, leads.website) as prospect_company_website,
        coalesce(contacts.frontier_score, leads.frontier_score) as prospect_frontier_score,
        coalesce(contacts.mql_reason, leads.mql_reason) as mql_reason,
        coalesce(contacts.mql_reason_details, leads.mql_reason_details) as mql_reason_details,
        contacts.bda_account_status,
        lower(coalesce(contacts.utm_campaign, leads.utm_campaign)) as utm_campaign,
        lower(coalesce(contacts.utm_medium, leads.utm_medium)) as utm_medium,
        lower(coalesce(contacts.utm_source, leads.utm_source)) as utm_source,
        lower(coalesce(contacts.utm_content, leads.utm_content)) as utm_content,
        lower(coalesce(contacts.utm_term, leads.utm_term)) as utm_term,
        lower(coalesce(contacts.utm_place, leads.utm_place)) as utm_place,
        lower(coalesce(contacts.meeting_type_booked, leads.meeting_type_booked)) as meeting_type_booked,
        lower(coalesce(contacts.demo_booking_status, leads.demo_booking_status)) as demo_booking_status,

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
        -- campaign name/utm_campaign part 6 is 'campaign details' of which part 2 is 'target'
        coalesce(
            lower(split_part(split_part(coalesce(contacts.utm_campaign, leads.utm_campaign), '_', 6), '-', 2)) = 'abm', false
        ) as is_abm_campaign,
        /* The logic to determine if a campaign is a searchbrand campaign is unreliable due to ID-like utm_campaign.
           Directly setting to false and making necessary adjustments later.
        */
        false as is_searchbrand_type,

        -- Dates
        coalesce(contacts.last_activity_date, leads.last_activity_date) as last_activity_date,
        coalesce(contacts.marketing_engaged_date, leads.marketing_engaged_date) as marketing_engaged_date,
        coalesce(contacts.first_demo_occurred_date, leads.first_demo_occurred_date) as first_demo_occurred_date,
        iff(leads.lead_id is not null and leads.contact_id is null, leads.sales_ready_date, contacts.sales_ready_date) as sales_ready_date,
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

    qualify row_number() over (
        partition by coalesce(contacts.contact_id, leads.lead_id)
        order by coalesce(leads.lead_created_at, contacts.contact_created_at)
    ) = 1
),

with_marketing_programs as (
    select
        {{ dbt_utils.generate_surrogate_key(['lc.utm_medium', 'lc.is_searchbrand_type', 'lc.is_abm_campaign']) }}
            as marketing_program_unique_key,
        lc.*,
        coalesce(u.region, 'no_region_attributed') as prospect_owner_region,
        coalesce(u.sub_region, 'no_sub_region_attributed') as prospect_owner_sub_region,
        coalesce(u.segment, 'no_segment_attributed') as prospect_owner_segment,
        coalesce(mp.marketing_program, 'no_marketing_program_attributed') as marketing_program,
        coalesce(mp.marketing_team, 'no_marketing_team_attributed') as marketing_team
    from lead_contact as lc
        left join users as u
            on lc.prospect_owner_id = u.user_id
        left join marketing_programs as mp
            on marketing_program_unique_key = mp.unique_key
),

marketing_programs_fixed as (
    select
        wmp.* exclude (marketing_program),
        /* Get the correct marketing programs based on reliable searchbrand flag in marketing_campaigns which were all set to 'paid_search' previously*/
        iff(mc.is_searchbrand_type = true and mc.marketing_program_adjusted = 'paid_search', mc.marketing_program, wmp.marketing_program)
            as marketing_program,
        coalesce(mc.funnel_stage, 'no_funnel_stage_attributed') as funnel_stage,
        coalesce(mc.business_unit, 'no_business_unit_attributed') as business_unit
    from with_marketing_programs as wmp
        left join marketing_campaigns as mc
            on
                wmp.utm_source = mc.utm_source
                and wmp.utm_campaign = mc.campaign_join_key
                and wmp.marketing_program = mc.marketing_program_adjusted
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['mpf.prospect_email']) }} as prospect_email_id,
        mpf.*,
        coalesce(count(iff(mpf.account_id is not null, mpf.prospect_id, null)) over (partition by mpf.account_id), 0) as account_num_prospects,
        iff(account_num_prospects = 0, 1, account_num_prospects) as account_multiplier,
        least(
            coalesce(cast(mpf.lead_created_at as timestamp), current_timestamp),
            coalesce(cast(mpf.contact_created_at as timestamp), current_timestamp)
        ) as prospect_created_at,
        coalesce(au.account_user_lifecycle_status, 'new') as prospect_lifecycle_status
    from
        marketing_programs_fixed as mpf
        left join account_users as au
            on mpf.contact_id = au.contact_id
)

select * from final
