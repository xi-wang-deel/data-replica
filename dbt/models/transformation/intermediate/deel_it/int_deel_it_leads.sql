-- int_deel_it_leads

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_leads as (

    select
        id as lead_id,
        created_by,
        has_linked_account,
        account_id,
        is_submitted_for_approval,
        is_converted,
        opportunity_id,
        owner_id,
        sales_territory,
        company_name,
        contact_job_title,
        industry_l1,
        partner_type,
        website,
        status,
        booking_status,
        lead_source_category,
        lead_source,
        lead_source_priority,
        disqualified_reason,
        outreach_activity_in_sequence,
        outreach_current_sequence_step,
        country,
        is_approved,
        meeting_type,
        nurture_reason,
        created_at,
        created_date,
        first_responded_at,
        first_responded_date,
        indicated_timeframe,
        referred_at,
        converted_date,
        last_email_sent_at,
        last_remail_received_date,
        last_activity_date,
        referral_partner_account_id,
        hiring_strategy,
        company_size_segment,
        number_of_employees,
        number_of_countries_staff_is_based_in,
        number_of_remote_employees,
        number_of_remote_employees_outside_home,
        utm_source,
        utm_medium,
        utm_campaign,
        utm_content,
        utm_term,
        utm_attribution_date,
        gclid,
        do_not_call,
        is_deleted
    from {{ ref('stg_hofy_s3__salesforce_leads') }}
    where not is_deleted

),

lead_to_opportunity as (

    select
        lead_id,
        opportunity_id
    from {{ ref('int_deel_it_lead_to_opportunity') }}

),

accounts as (

    select
        id,
        organization_id,
        organization_name,
        industry_l1,
        industry_l1_source,
        territory as account_territory
    from {{ ref('int_deel_it_accounts') }}
    where is_customer

),

referral_partner_accounts as (

    select
        id,
        organization_id,
        organization_name
    from {{ ref('int_deel_it_accounts') }}

),

acquisition_channel_l2 as (

    select
        raw_lead_source,
        raw_lead_source_category,
        customer_acquisition_channel_l1
    from {{ ref('stg_seeds__deel_it_acquisition_channel_taxonomy') }}
    where raw_lead_source is not null

),

acquisition_channel_l1 as (

    select distinct
        raw_lead_source_category,
        customer_acquisition_channel_l1
    from {{ ref('stg_seeds__deel_it_acquisition_channel_taxonomy') }}
    where raw_lead_source is null

),

lead_costs as (

    select
        lead_id,
        lead_cost_amount,
        lead_cost_currency
    from {{ ref('int_deel_it_lead_acquisition_costs') }}

),

leads as (

    select
        raw_leads.lead_id,
        raw_leads.created_by,
        raw_leads.has_linked_account,
        raw_leads.account_id,
        raw_leads.is_submitted_for_approval,
        raw_leads.is_converted,
        lead_to_opportunity.opportunity_id,
        raw_leads.owner_id,
        raw_leads.sales_territory,
        raw_leads.company_name,
        raw_leads.contact_job_title,
        raw_leads.partner_type,
        raw_leads.website,
        raw_leads.status,
        raw_leads.booking_status,
        raw_leads.lead_source_category,
        raw_leads.lead_source,
        raw_leads.disqualified_reason,
        raw_leads.outreach_activity_in_sequence,
        raw_leads.outreach_current_sequence_step,
        raw_leads.country,
        raw_leads.is_approved,
        raw_leads.meeting_type,
        raw_leads.nurture_reason,
        raw_leads.created_at,
        raw_leads.created_date,
        raw_leads.first_responded_at,
        raw_leads.first_responded_date,
        raw_leads.indicated_timeframe,
        raw_leads.referred_at,
        raw_leads.converted_date,
        raw_leads.last_email_sent_at,
        raw_leads.last_remail_received_date,
        raw_leads.last_activity_date,
        raw_leads.referral_partner_account_id,
        raw_leads.hiring_strategy,
        raw_leads.company_size_segment,
        raw_leads.number_of_employees,
        raw_leads.number_of_countries_staff_is_based_in,
        raw_leads.number_of_remote_employees,
        raw_leads.number_of_remote_employees_outside_home,
        raw_leads.utm_source,
        raw_leads.utm_medium,
        raw_leads.utm_campaign,
        raw_leads.utm_content,
        raw_leads.utm_term,
        raw_leads.utm_attribution_date,
        raw_leads.gclid,
        raw_leads.do_not_call,
        lead_costs.lead_cost_amount,
        lead_costs.lead_cost_currency,
        accounts.organization_id,
        accounts.organization_name,
        accounts.account_territory,
        coalesce(
            raw_leads.industry_l1,
            accounts.industry_l1
        ) as industry_l1,
        case
            when raw_leads.industry_l1 is not null then 'leads.industry'
            else accounts.industry_l1_source
        end as industry_l1_source,
        (
            coalesce(
                raw_leads.status != 'Disqualified'
                and raw_leads.lead_source_priority = 'P1', false
            )
        ) as is_marketing_qualified_lead,
        referral_partner_accounts.organization_id as referral_partner_organization_id,
        referral_partner_accounts.organization_name as referral_partner_organization_name,
        coalesce(
            acquisition_channel_l2.customer_acquisition_channel_l1,
            acquisition_channel_l1.customer_acquisition_channel_l1,
            'Not in Salesforce'
        ) as customer_acquisition_channel_l1,
        case
            when raw_leads.account_id = '0018d00000Qv6zOAAR' then 'Deel'
            when raw_leads.referral_partner_account_id = '0018d00000QvgMjAAJ' then 'Deel - Reseller Partner'
            when raw_leads.referral_partner_account_id = '0018d00000Qvg0mAAB' then 'Deel - Referral Partner'
            else 'Not Deel'
        end as deel_customer_type
    from raw_leads
        left join lead_to_opportunity
            on raw_leads.lead_id = lead_to_opportunity.lead_id
        left join lead_costs
            on raw_leads.lead_id = lead_costs.lead_id
        left join accounts
            on raw_leads.account_id = accounts.id
        left join referral_partner_accounts
            on raw_leads.referral_partner_account_id = referral_partner_accounts.id
        left join acquisition_channel_l2
            on
                raw_leads.lead_source
                = acquisition_channel_l2.raw_lead_source
                and raw_leads.lead_source_category
                = acquisition_channel_l2.raw_lead_source_category
                and raw_leads.lead_source is not null
        left join acquisition_channel_l1
            on
                raw_leads.lead_source_category
                = acquisition_channel_l1.raw_lead_source_category
                and raw_leads.lead_source is null

),

final as (

    select
        lead_id,
        created_by,
        has_linked_account,
        account_id,
        is_submitted_for_approval,
        is_converted,
        opportunity_id,
        owner_id,
        sales_territory,
        company_name,
        contact_job_title,
        partner_type,
        website,
        status,
        booking_status,
        lead_source_category,
        lead_source,
        disqualified_reason,
        outreach_activity_in_sequence,
        outreach_current_sequence_step,
        country,
        is_approved,
        meeting_type,
        nurture_reason,
        created_at,
        created_date,
        first_responded_at,
        first_responded_date,
        indicated_timeframe,
        referred_at,
        converted_date,
        last_email_sent_at,
        last_remail_received_date,
        last_activity_date,
        referral_partner_account_id,
        hiring_strategy,
        company_size_segment,
        number_of_employees,
        number_of_countries_staff_is_based_in,
        number_of_remote_employees,
        number_of_remote_employees_outside_home,
        utm_source,
        utm_medium,
        utm_campaign,
        utm_content,
        utm_term,
        utm_attribution_date,
        gclid,
        do_not_call,
        lead_cost_amount,
        lead_cost_currency,
        organization_id,
        organization_name,
        account_territory,
        industry_l1,
        industry_l1_source,
        is_marketing_qualified_lead,
        referral_partner_organization_id,
        referral_partner_organization_name,
        customer_acquisition_channel_l1,
        deel_customer_type
    from leads

)

select *
from final
